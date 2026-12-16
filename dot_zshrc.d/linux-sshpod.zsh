# ----------------------------------------------------------------------------
# Land interactive OpenSSH / Herdr shells inside the sshpod workspace folder
# ----------------------------------------------------------------------------
if [[ -o interactive ]] \
  && [[ -n "${SSHPOD_WORKSPACE_FOLDER:-}" ]] \
  && [[ -d "$SSHPOD_WORKSPACE_FOLDER" ]] \
  && [[ "$PWD" == "/" || "$PWD" == "$HOME" ]]; then
  CDPATH='' cd -- "$SSHPOD_WORKSPACE_FOLDER" || :
fi
