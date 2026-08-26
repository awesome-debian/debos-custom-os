#!/bin/sh
# Interactive-shell-only hint; skip scripts/CI/ansible so non-interactive
# SSH sessions never see this or hang waiting on it.
case $- in
  *i*) ;;
  *) return 2>/dev/null || exit 0 ;;
esac

if [ -x /usr/local/bin/swecha ]; then
  echo "App stack available — run 'swecha apps status' to install browsers, office, dev tools, and more."
fi
