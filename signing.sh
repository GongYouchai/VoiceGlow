# Shared by build.sh and package.sh. Keep the maintainer identity outside Git.
config="$HOME/Library/Application Support/VoiceGlow/signing-identity"
if [[ -z "${VOICEGLOW_SIGN_IDENTITY+x}" && -f "$config" ]]; then
  VOICEGLOW_SIGN_IDENTITY=$(cat "$config")
fi
identity=${VOICEGLOW_SIGN_IDENTITY-}
if [[ -n "${VOICEGLOW_SIGN_IDENTITY+x}" ]]; then
  if [[ "$identity" != "Developer ID Application: "* ]] ||
     ! security find-identity -v -p codesigning | grep -Fq "\"$identity\""; then
    echo "Configured Developer ID Application identity unavailable" >&2
    exit 1
  fi
fi
