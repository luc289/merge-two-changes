#!/usr/bin/env bash
# Exit gate : décide à partir de la réponse que ServiceNow a déjà renvoyée à
# l'action servicenow-devops-change (aucun nouvel appel à ServiceNow).
# L'action n'aboutit que lorsque ServiceNow répond « approuvé » ; le job de
# changement la traduit en APPROVAL=approved, sinon not_approved.
#
# Env : TYPE (PATCH | RELEASE | DOC), CHG (numéro du changement), APPROVAL
# Sortie : 0 si le pipeline peut se terminer, 1 sinon (motif → $GITHUB_OUTPUT reason).
set -uo pipefail

summary() { echo "$1" >> "${GITHUB_STEP_SUMMARY:-/dev/null}"; }
block() {
  echo "::error title=Exit gate::$1"
  echo "reason=$1" >> "${GITHUB_OUTPUT:-/dev/null}"
  summary "### Exit gate : BLOQUÉ — $1"
  exit 1
}

if [ "${TYPE:-}" = DOC ]; then
  summary "### Exit gate : OK — PR DOC, aucun changement requis"
  exit 0
fi

[ -n "${CHG:-}" ] || block "Aucun changement ServiceNow n'a été créé (type ${TYPE:-?})."
[ "${APPROVAL:-}" = approved ] || block "ServiceNow n'a pas répondu « approuvé » pour $CHG (refusé, annulé ou délai dépassé)."

summary "### Exit gate : OK — $CHG approuvé par ServiceNow"
