#!/bin/bash
# Menu outcomes. Three things a menu can end in, plus one for an action that was
# backed out of partway:
#   Enter or 0 at a menu     -> rc 2 (run_step: no banner, no pause), nothing printed
#   a typo at a menu         -> "Invalid choice." once, the same prompt again, then rc 2 on 0
#   an action backed out of  -> rc 3 (run_step: "– Nothing changed", no DONE)
# Every numbered menu in setup.sh is driven here with "", "0" and "99\n0". The menu
# functions are the real ones (extract_fn); everything else they call is a no-op
# stub, and the input only ever backs out or mistypes, so no action can run.
# Run: bash tests/menu-outcomes.sh   (non-zero on any failure)
# SETUP_SH=<file> tests another copy of setup.sh (fail-first check).
H=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
. "$H/lib.sh"
SRC=${SETUP_SH:-$H/../setup.sh}
T=$(mktemp -d) || exit 1
trap 'rm -rf "$T"' EXIT
GREEN= RED= YELLOW= BLUE= BOLD= DIM= NC=
fail() { echo "FAIL: $*"; }; info() { echo "I: $*"; }; warn() { echo "W: $*"; }; ok() { echo "O: $*"; }
clear() { :; }
# Anything a menu calls that is not defined here is a no-op (rc 0), and the commands that
# could touch the machine are stubbed out, so nothing real runs.
command_not_found_handle() { return 0; }
for c in sudo ssh docker sg systemctl dnf tailscale firewall-cmd git curl rpm lsblk findmnt \
         hostname journalctl qrencode wg rsync crontab xrdp syncthing; do eval "$c() { return 0; }"; done
MENUS="step_firewall step_tailscale _ts_server_step step_storage _storage_mount _storage_unmount
 _pick_container _services_logs step_services_wrapper step_services step_syncthing
 _syncthing_server_step step_remotedesktop _wg_remove_peer step_wireguard step_immich
 step_adguard step_immich_backup_menu _sync_execute_or_schedule _sync_pick_schedule
 _sync_edit_job _pick_copy_mode _sync_one_time_backup step_manage_sync step_sync step_power
 step_reset_password step_samba _two_sided_gate _ask_path step_immich_config _on_server
 run_step _confirm_yn _is_server"
for f in _menu_choice $MENUS; do extract_fn "$f" "$SRC"; done > "$T/fn.sh"
source "$T/fn.sh"
type _menu_choice >/dev/null 2>&1 || echo "FAIL  setup: _menu_choice not found in $SRC (unfixed copy?)"
_show_menu_header() { :; }

# menu NAME  FUNCTION [ARGS]  ::  PRE    (PRE = shell code that puts the world in the state the menu needs)
declare -a M_NAME M_CALL M_PRE
add() { M_NAME+=("$1"); M_CALL+=("$2"); M_PRE+=("${3:-}"); }
add firewall             step_firewall
add tailscale-laptop     step_tailscale          '_two_sided_gate() { return 10; }'
add tailscale-server     _ts_server_step
add storage              step_storage
add storage-mount        _storage_mount          'lsblk() { case "$*" in *NAME,TRAN*) echo "sdb usb";; *) echo "sdb1 10G ext4 DATA";; esac; }'
add storage-unmount      _storage_unmount        'lsblk() { case "$*" in *"-rno NAME /dev"*) echo sdb1;; *SIZE*) echo 10G;; *) echo "sdb usb";; esac; }; findmnt() { echo /mnt/x; }'
add pick-container       _pick_container         'sudo() { [[ "$*" == *"docker ps"* ]] && echo c1; return 0; }'
add logs-container       _services_logs          'sg() { echo c1; }'
add services-laptop      step_services_wrapper
add services-server      step_services
add syncthing-laptop     step_syncthing          '_is_server() { return 1; }; _two_sided_gate() { return 10; }; _syncthing_server_probe() { echo up; }'
add syncthing-server     _syncthing_server_step  '_syncthing_exists() { return 0; }'
add remote-desktop       step_remotedesktop
add wg-installed         step_wireguard          'sudo() { return 0; }'
add wg-remove-peer       _wg_remove_peer         'sudo() { echo "# alice"; return 0; }'
add immich               step_immich
add adguard-no-tailscale step_adguard            '_ts_running() { return 1; }'
add adguard-manage       step_adguard            '_ts_running() { return 0; }; _ts_ipv4() { echo 100.1.1.1; }; sudo() { [[ "$*" == *"docker ps"* ]] && echo adguard; return 0; }'
add immich-backup        step_immich_backup_menu
add sync-run-or-schedule '_sync_execute_or_schedule upload /a /b contents append' '_sync_job_operands() { :; }'
add sync-pick-schedule   _sync_pick_schedule
add sync-edit-job-pick   _sync_edit_job          '_sync_list_jobs() { _sync_jobs=(j1); echo "  1) j1"; }'
add sync-copy-mode       '_pick_copy_mode /x/y true /d'
add sync-one-time        _sync_one_time_backup
add manage-sync          step_manage_sync
add sync-files           step_sync
add power                step_power
add reset-password       step_reset_password
add samba-new            step_samba              '_smb_exists() { return 1; }'
add samba-installed      step_samba              '_smb_exists() { return 0; }'
gate_partial() { _two_sided_gate X "" installed true true true; }
add two-sided-partial    gate_partial

CHECK_DIAG='rc=$RC out=$(tr "\n" "|" <<<"$OUT" | cut -c1-200)'
drive() { # idx input   -> OUT RC
  local i=$1
  OUT=$( ( eval "${M_PRE[$i]}"; ${M_CALL[$i]} ) <<<"$2" 2>&1 ); RC=$?
}
for i in "${!M_NAME[@]}"; do
  n=${M_NAME[$i]}
  drive $i $'\n'
  check "E-$n" "$n: Enter -> rc 2, no Invalid / DONE" '[ $RC = 2 ] && ! grep -qE "Invalid|DONE" <<<"$OUT"'
  drive $i $'0\n'
  check "Z-$n" "$n: 0 -> rc 2, no Invalid / DONE" '[ $RC = 2 ] && ! grep -qE "Invalid|DONE" <<<"$OUT"'
  drive $i $'99\n0\n'
  check "T-$n" "$n: 99 then 0 -> Invalid choice once, re-asked, rc 2" '[ $RC = 2 ] && [ "$(grep -c "Invalid choice" <<<"$OUT")" = 1 ]'
  drive $i ""
  check "X-$n" "$n: closed stdin -> rc 2 (no endless re-ask)" '[ $RC = 2 ]'
done

# run_step outcomes for a step that returns 0 / 1 / 2 / 3
st0() { echo body; }; st1() { echo body; return 1; }; st2() { return 2; }; st3() { return 3; }
# read -p shows its prompt only on a terminal, so a stub read marks the "Press Enter" pause
rs() { OUT=$( read() { [[ "$*" == *"Press Enter"* ]] && echo "PAUSE"; builtin read "$@"; }; run_step "[9] Thing" "$1" <<<$'\n' 2>&1 ); RC=$?; }
rs st0; check R0 "run_step: rc 0 -> DONE banner + Press Enter" '[[ "$OUT" == *"Thing — DONE"* && "$OUT" == *PAUSE* && "$OUT" != *FAILED* ]]'
rs st1; check R1 "run_step: rc 1 -> FAILED banner + Press Enter" '[[ "$OUT" == *"Thing — FAILED"* && "$OUT" == *PAUSE* && "$OUT" != *DONE* ]]'
rs st2; check R2 "run_step: rc 2 -> no banner, no pause, no Nothing changed" '[[ "$OUT" != *DONE* && "$OUT" != *FAILED* && "$OUT" != *PAUSE* && "$OUT" != *"Nothing changed"* ]]'
rs st3; check R3 "run_step: rc 3 -> '– Nothing changed' + Press Enter, no DONE / FAILED" '[[ "$OUT" == *"– Nothing changed"* && "$OUT" == *PAUSE* && "$OUT" != *DONE* && "$OUT" != *FAILED* ]]'

# rc 3 survives the server hop: `ssh -t host ./setup.sh --run step` exits with the step's code
SERVER_USER=u; SERVER_IP=h
ssh() { return 3; }; _is_server() { return 1; }
OUT=$(_on_server step_x 2>&1); RC=$?
check H3 "_on_server passes the step's rc 3 through the ssh hop" '[ $RC = 3 ]'
unset -f ssh _is_server; for c in ssh; do eval "$c() { return 0; }"; done

# real mid-flow cancels -> 3, also when errexit is on (the server's `setup.sh --run`)
_is_server() { return 0; }
OUT=$( ( set -e; step_power <<<$'1\nn\n' ) 2>&1 ); RC=$?
check C1 "Power > Shutdown, answer n -> rc 3 (under set -e), nothing shut down" '[ $RC = 3 ]'
OUT=$( ( step_power <<<$'2\nn\n' ) 2>&1 ); RC=$?
check C2 "Power > Restart, answer n -> rc 3" '[ $RC = 3 ]'
OUT=$( ( _ask_path photo_path "Path to photos folder" <<<$'q\n' ) 2>&1 ); RC=$?
check C3 "path prompt, q = back -> rc 3" '[ $RC = 3 ]'
OUT=$( ( _confirm_yn "Go?" <<<$'n\n' ) 2>&1 ); RC=$?
check C4 "_confirm_yn n stays rc 1 (the callers turn it into 3)" '[ $RC = 1 ]'
OUT=$( ( _two_sided_gate X "" "installed" true true true <<<$'1\n' ) 2>&1 ); RC=$?
check C5 "a menu pick that runs an action is not Back (rc is the action's, 0 here)" '[ $RC = 0 ]'
OUT=$( ( _confirm_yn "Go?" </dev/null ) 2>&1 ); RC=$?
check C6 "_confirm_yn on EOF / Ctrl-D is rc 1, not yes" '[ $RC = 1 ]'
# 16 -> 5 -> Run now: the action's own rc passes through (a failed run must not read as DONE)
for r in 0 1 2 3; do
  _immich_backup_run() { return $r; }
  OUT=$( ( step_immich_backup_menu <<<$'3\n' ) 2>&1 ); RC=$?
  check C7-$r "backup menu: Run now returning $r -> menu returns $r" "[ \$RC = $r ]"
done
unset -f _immich_backup_run

check_total
