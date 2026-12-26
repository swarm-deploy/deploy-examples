#!/bin/sh
set -eu

umask 077
mkdir -p "$CODEX_HOME"

# Exercise the sandbox before anyone signs in. The label must be checked
# from inside the sandbox, not from the unconfined parent process.
if [ "$(command -v bwrap)" != /usr/bin/bwrap ] ||
   ! timeout 25s codex sandbox -c 'sandbox_mode="workspace-write"' -- /bin/sh -ec '
       grep -Fxq "unpriv_bwrap (enforce)" /proc/self/attr/current
       probe=$(mktemp /workspace/.codex-check.XXXXXX)
       rm "$probe"
   '
then
    echo "Codex sandbox check failed. Check bubblewrap, the host AppArmor profile and the service security options." >&2
    exit 1
fi

echo "Codex sandbox ready: unpriv_bwrap (enforce), workspace writable"
# Keep the disposable task available for interactive docker exec sessions.
exec sleep infinity
