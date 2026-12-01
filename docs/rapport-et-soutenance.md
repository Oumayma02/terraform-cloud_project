# Plan du rapport (10 à 15 pages) et de la soutenance

> Les textes ci-dessous sont des **pistes déjà rédigées** à reformuler avec vos mots. Les résultats de tests, captures et coûts réels
> doivent venir de **votre** déploiement (voir `tests.md`).

## Rapport synthétique - 12 pages environ

| Section | Pages | Contenu | Source dans le dépôt |
|---|---|---|---|
| Page de garde + sommaire | 1 | titre, auteurs, date, lien du dépôt Git | - |
| 1. Contexte et objectifs | 1 | application Web hautement disponible, IaC, CI/CD | énoncé |
| 2. Architecture | 2 | schéma, plan d'adressage, flux, choix (pas de NAT, endpoint S3, SG chaînés) | `architecture.md`, `architecture.png` |
| 3. Modules Terraform | 2 | rôle de chacun des 6 modules, variables, sorties, `for_each`, `cidrsubnet`, validations | `modules/*/README.md` |
| 4. Environnements et état distant | 1 | dev/test/prod, un état par env, bucket S3 chiffré + versioning + lockfile, bootstrap | `bootstrap/`, `environments/` |
| 5. Sécurité | 1,5 | tableau exigences -> implémentation, gestion des secrets, risques résiduels | `security.md` |
| 6. Pipeline CI/CD | 1,5 | étapes fmt/init/validate/plan, approbation manuelle, secrets/OIDC, protections de branche | `cicd-setup.md`, `ci.yml`, `deploy.yml`, `destroy.yml` |
| 7. Tests et résultats | 1,5 | tableau des 9 tests + captures | `tests.md`, `evidence/` |
| 8. Coûts | 0,5 | ressources facturées, estimation, destruction | `costs.md` |
| 9. Difficultés, limites, améliorations | 1 | HTTPS/ACM, NAT ou endpoints pour sortie, SSM, WAF, monitoring CloudWatch, multi-région | `README.md` §12 |
| Conclusion + annexes | 0,5 | bilan, commandes utiles | - |

### Difficultés réalistes à raconter (si elles vous sont arrivées)

- Clés AWS Academy temporaires -> secrets GitHub à renouveler ; impossibilité de créer des rôles IAM -> `LabInstanceProfile`.
- Instances privées sans Internet -> endpoint S3 pour que `dnf install nginx` fonctionne.
- Nom de bucket global déjà pris -> suffixe unique.
- Cycle de dépendance entre security groups -> règles séparées (`aws_vpc_security_group_*_rule`).
- Dossier `.terraform` (650 Mo) à ne jamais versionner.

## Soutenance - 15 minutes + démonstration

| Minutes | Diapositive | Message clé |
|---|---|---|
| 0-1 | Titre | projet, équipe |
| 1-3 | Besoin et objectifs | pourquoi IaC + CI/CD |
| 3-6 | Architecture | schéma, flux Internet -> ALB -> EC2 -> RDS, 2 AZ |
| 6-8 | Modules et environnements | réutilisation, un état par environnement |
| 8-10 | Sécurité | SG chaînés, instances privées, chiffrement, secrets hors Git |
| 10-12 | Pipeline | PR -> plan commenté -> approbation -> apply |
| 12-13 | Coûts | ~2 USD/jour/env, destruction immédiate |
| 13-15 | Tests + limites | résultats, améliorations |

### Démonstration (ordre conseillé, prévoir un plan B avec captures)

1. Ouvrir une Pull Request -> montrer fmt/validate/plan verts et le commentaire de plan.
2. `terraform apply` de dev (lancer **avant** la soutenance : l'ALB met 3-5 min à devenir Healthy).
3. Ouvrir l'URL de l'ALB, actualiser : hôtes/AZ différents.
4. `scripts/failover-test.sh dev` : une instance arrêtée, le site reste disponible.
5. Montrer RDS privé (Publicly accessible = No) et le test de refus depuis Internet.
6. `scripts/destroy.sh dev` : destruction maîtrisée.

### Questions probables

- Pourquoi pas de NAT Gateway ? (coût, besoin limité aux dépôts S3 ; limite : pas d'accès Internet sortant)
- Comment évitez-vous que deux personnes appliquent en même temps ? (lockfile S3)
- Où est le mot de passe de la base ? (variable sensible, secret GitHub, jamais dans Git ; présent chiffré dans l'état)
- Comment empêcher un déploiement prod accidentel ? (workflow manuel, `main` uniquement, reviewers obligatoires)
- Que se passe-t-il si une AZ tombe ? (ALB + ASG sur 2 AZ ; RDS Multi-AZ en prod)
