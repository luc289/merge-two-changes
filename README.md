# merge-two-changes

Démo : chaque pull request est classée **PATCH**, **RELEASE** ou **DOC**, puis passe par **deux changements ServiceNow DevOps** : l'un juste avant le merge, l'autre avant le déploiement en production. Les changements sont créés avec l'action du Marketplace `ServiceNow/servicenow-devops-change`.

Le service est volontairement minimal (`/health`, `/version`, sans dépendance). Ce qui compte, c'est le flux.

## Flux

```
PR pipeline (pull_request)
  Classify → Build → Test → Change merge PATCH|RELEASE → Exit gate → Automerge ─┐
                                                                                 │ workflow_dispatch
Deploy                                                                           ▼
  Resolve → Build → Deploy dev → Change deploy PATCH|RELEASE → Exit gate → Deploy prod
```

| Type | Détection | Changement 1 (merge) | Changement 2 (déploiement) |
|---|---|---|---|
| RELEASE | label `type:release` ou branche `release/*` | **DevOps** (modèle complexe, ITIL normal) | **DevOps** |
| PATCH | label `type:patch`, ou tout autre changement de code | **DevOps Simplified** | **DevOps Simplified** |
| DOC | label `type:doc`, ou uniquement `docs/**`, `*.md`, `LICENSE` | aucun, merge automatique | aucun déploiement |

Un label `type:*` l'emporte toujours sur la détection automatique (voir [`scripts/classify.sh`](scripts/classify.sh)).

## Exit gate

Chaque pipeline se termine par un **Exit gate** :

- le job de changement attend la décision de ServiceNow, et l'action ne réussit que si ServiceNow répond « approuvé » ;
- le gate lit cette réponse déjà reçue, sans nouvel appel à ServiceNow ([`scripts/exit-gate.sh`](scripts/exit-gate.sh)) ;
- sans changement approuvé (refusé, annulé, délai dépassé ou aucun changement créé), le gate **bloque** : pas de merge, ou pas de déploiement en prod ;
- il **alerte** alors en ouvrant une issue `[ALERTE] Exit gate bloqué…` avec le motif, le changement et le lien du run.

## Configuration

### GitHub

**Settings › Secrets and variables › Actions** :

| Type | Nom | Valeur |
|---|---|---|
| Variable | `SN_DEVOPS_USER` | utilisateur d'intégration ServiceNow (rôle `sn_devops.integration`) |
| Secret | `SN_DEVOPS_PASSWORD` | mot de passe de cet utilisateur |
| Variable | `SN_INSTANCE_URL` | `https://<instance>.service-now.com` |
| Variable | `SN_ORCHESTRATION_TOOL_ID` | sys_id de l'outil GitHub (`sn_devops_tool`) |

Les environnements `dev` et `prod` sont créés automatiquement au premier run.

### ServiceNow

1. L'outil GitHub (DevOps › Tools) doit voir ce dépôt : relancer la découverte si besoin.
2. Sur les pipelines `luc289/merge-two-changes/PR pipeline` et `luc289/merge-two-changes/Deploy`, cocher **Change control** sur les étapes de changement et choisir le modèle :

| Étape | Modèle |
|---|---|
| Change merge PATCH, Change deploy PATCH | DevOps Simplified |
| Change merge RELEASE, Change deploy RELEASE | DevOps |

## Limites (volontaires pour la démo)

- Les déploiements sont simulés : démarrage du service et sonde `/health` sur le runner.
- Le merge est fait par `GITHUB_TOKEN`, qui ne déclenche pas l'événement `push` : le job Automerge lance donc `deploy.yml` lui-même. Un merge manuel déclenche Deploy par `push`, et le type est alors recalculé depuis la PR du commit.
# merge-two-changes
Démo : PR classée PATCH / RELEASE / DOC, 2 changements ServiceNow DevOps (merge puis déploiement), exit gate sur l'approbation
