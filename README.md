# User App — Projet DevOps & SRE

## 1. Présentation du projet

L'objectif de ce projet est de déployer une application web accessible publiquement sur AWS, avec une infrastructure automatisée et une chaîne CI/CD complète.

L'application permet d'ajouter, de consulter et de supprimer des utilisateurs.

Compte tenu de la contrainte de temps de quatre heures, j'ai privilégié une solution simple, fonctionnelle et évolutive, tout en prenant en compte les problématiques de sécurité, de résilience, de scalabilité et d'exploitation.

## 2. Architecture technique

L'application repose sur une architecture trois tiers :

- **Frontend :** React et Nginx.
- **Backend :** Java 21 et Spring Boot.
- **Base de données :** PostgreSQL sur Amazon RDS.

```mermaid
flowchart TD
    U[Utilisateur] --> LB[AWS Load Balancer]
    LB --> F[Frontend React / Nginx]
    F --> B[Backend Spring Boot]
    B --> DB[(PostgreSQL RDS)]
```

Le frontend et le backend sont conteneurisés avec Docker et déployés sur Kubernetes dans un cluster Amazon EKS.

Le frontend est accessible depuis Internet via un Load Balancer. Le backend et la base de données ne sont pas directement exposés publiquement.

## 3. Technologies utilisées

| Technologie | Utilisation |
|---|---|
| React | Interface utilisateur |
| Spring Boot | API REST |
| PostgreSQL | Stockage des données |
| Docker | Conteneurisation |
| Kubernetes / EKS | Orchestration des conteneurs |
| Terraform | Création de l'infrastructure AWS |
| GitHub Actions | Automatisation CI/CD |
| Amazon ECR | Stockage des images Docker |
| Amazon RDS | Base de données managée |
| Trivy | Scan de vulnérabilités |
| AWS IAM / OIDC | Authentification et gestion des accès |
| AWS Secrets Manager | Gestion des identifiants |

## 4. Structure du projet

```text
user-app/
├── .github/workflows/
│   ├── ci.yml
│   └── cd.yml
├── backend/
├── frontend/
├── infrastructure/
│   └── terraform/
│       ├── bootstrap/
│       ├── environments/prod/
│       └── modules/
├── kubernetes/
│   └── prod/
├── scripts/
├── docker-compose.ci.yml
├── .gitignore
└── README.md
```

J'ai séparé le code applicatif, l'infrastructure et les configurations de déploiement afin de faciliter la maintenance et les évolutions futures.

## 5. Infrastructure AWS

J'ai utilisé Terraform pour automatiser la création de l'infrastructure.

L'infrastructure comprend :

- Un VPC réparti sur deux zones de disponibilité.
- Des subnets publics et privés.
- Un cluster EKS avec des nœuds privés.
- Deux repositories ECR pour les images Docker.
- Une base PostgreSQL sur Amazon RDS.
- Des rôles et permissions IAM.
- Un fournisseur OIDC pour GitHub Actions.
- Un bucket S3 pour le stockage du Terraform State.

J'ai organisé Terraform en plusieurs modules : VPC, EKS, ECR, RDS et IAM. Cette approche permet de réutiliser les composants et de faire évoluer l'infrastructure plus facilement.

### Création de l'infrastructure

Après configuration des accès AWS, des variables Terraform et du backend S3 :

```bash
cd infrastructure/terraform/environments/prod

terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
```

### Connexion au cluster

```bash
aws eks update-kubeconfig \
  --region eu-west-1 \
  --name user-app-prod-eks \
  --profile myapp

kubectl get nodes
```

## 6. Pipeline CI/CD

J'ai choisi GitHub Actions pour automatiser les différentes étapes de livraison.

J'ai séparé la CI et la CD dans deux workflows afin de distinguer la validation du code du déploiement en production.

### Continuous Integration — CI

Le pipeline CI réalise les étapes suivantes :

1. Compilation et vérification du backend.
2. Build du frontend.
3. Construction des images Docker.
4. Scan de sécurité avec Trivy.
5. Tests d'intégration avec Docker Compose.
6. Smoke Tests.
7. Publication des images dans Amazon ECR.

Chaque image est identifiée par le SHA du commit Git, ce qui permet de retrouver précisément la version déployée.

### Continuous Deployment — CD

Une fois la CI réussie à la suite d'un push sur la branche principale, la CD se déclenche automatiquement.

Elle permet de :

1. S'authentifier auprès d'AWS via OIDC.
2. Se connecter au cluster EKS.
3. Vérifier la disponibilité des images dans ECR.
4. Mettre à jour les Deployments Kubernetes.
5. Vérifier le bon déroulement du Rolling Update.
6. Exécuter les Smoke Tests après le déploiement.

```mermaid
flowchart TD
    A[Git Push] --> B[Build et tests]
    B --> C[Docker Build]
    C --> D[Scan Trivy]
    D --> E[Tests integration]
    E --> F[Publication ECR]
    F --> G[Deploiement EKS]
    G --> H[Smoke Tests]
```

Le déploiement initial des ressources Kubernetes est réalisé séparément. Les mises à jour applicatives suivantes sont automatisées.

## 7. Sécurité

Plusieurs mécanismes de sécurité ont été pris en compte :

- Utilisation d'OIDC pour éviter le stockage de clés AWS permanentes dans GitHub.
- Scan des images Docker avec Trivy avant leur publication.
- Isolation du backend et de la base de données.
- Gestion des identifiants RDS avec AWS Secrets Manager.
- Injection des identifiants dans les pods via Kubernetes Secrets.
- Chiffrement du stockage RDS et du Terraform State.
- Exclusion des fichiers sensibles du repository Git.

L'application étant une démonstration technique, elle ne doit pas être utilisée avec des données personnelles réelles.

## 8. Résilience

Pour améliorer la disponibilité de l'application, j'ai intégré plusieurs mécanismes natifs de Kubernetes :

- Deux replicas pour le frontend et le backend.
- Readiness Probes pour contrôler la disponibilité des pods.
- Liveness Probes pour détecter les dysfonctionnements.
- Startup Probe pour le démarrage du backend.
- Rolling Update pour limiter les interruptions pendant les déploiements.
- Requests et Limits pour encadrer la consommation des ressources.

Kubernetes permet également de recréer automatiquement un pod en cas de défaillance.

Des tests de résilience complémentaires restent nécessaires pour vérifier le comportement réel de l'application en cas d'incident.

## 9. Scalabilité

L'architecture permet de faire évoluer indépendamment le frontend et le backend en augmentant le nombre de replicas.

Pour automatiser cette montée en charge, je prévois de finaliser et de valider le Horizontal Pod Autoscaler avec la configuration suivante :

- Minimum : 2 pods backend.
- Maximum : 4 pods backend.
- Seuil CPU cible : 70 %.

L'étape suivante serait de réaliser des tests de charge et de mettre en place le scaling automatique des nœuds Kubernetes avec Karpenter ou Cluster Autoscaler.

## 10. Observabilité

Pour cette première version, je m'appuie sur les outils natifs de Kubernetes et les capacités de supervision d'AWS CloudWatch.

Les commandes suivantes permettent de vérifier l'état de l'application et d'effectuer un premier diagnostic.

### État des ressources

```bash
kubectl get pods,svc,deployments -n user-app
```

### Logs applicatifs

```bash
kubectl logs -l app=backend -n user-app

kubectl logs -l app=frontend -n user-app
```

### Événements Kubernetes

```bash
kubectl get events -n user-app
```

### Métriques CPU et mémoire

Après installation de Metrics Server :

```bash
kubectl top nodes

kubectl top pods -n user-app
```

Une plateforme de monitoring plus complète fait partie des prochaines améliorations.

## 11. Validation de l'application

Pour récupérer l'adresse publique :

```bash
kubectl get svc frontend -n user-app
```

Pour vérifier le fonctionnement de l'application :

```bash
bash scripts/smoke-test.sh "$APP_URL"
```

Les pipelines CI et CD ont été exécutés avec succès.

Les tests complémentaires à réaliser concernent principalement la montée en charge, la persistance des données et le comportement de l'application en cas de défaillance.

## 12. Difficultés rencontrées

### Authentification AWS avec OIDC

Lors de l'exécution de la CI, GitHub Actions ne parvenait pas à s'authentifier auprès d'AWS.

Après analyse des logs et vérification avec AWS CLI, j'ai identifié que le fournisseur OIDC était absent.

J'ai corrigé la configuration Terraform, recréé le fournisseur et relancé le pipeline avec succès.

### Déploiement Kubernetes

J'ai également rencontré une erreur lors de l'application des manifests Kubernetes.

Après analyse, j'ai identifié une variable contenant un tag d'image vide ainsi que des références de configuration incorrectes.

J'ai corrigé les références et récupéré le bon tag depuis ECR.

Pour éviter ce type de problème, une validation automatique des manifests YAML et des variables obligatoires pourrait être ajoutée dans la CI.

## 13. Améliorations à apporter

Avec plus de temps, voici les améliorations que je mettrais en place pour rendre cette solution réellement adaptée à un environnement de production.

### Observabilité

- Intégrer Spring Boot Actuator et Micrometer pour exposer les métriques applicatives.
- Déployer Prometheus et Grafana pour superviser les applications.
- Centraliser les logs avec Fluent Bit et CloudWatch Logs.
- Intégrer OpenTelemetry pour le tracing distribué.
- Mettre en place des alertes sur les erreurs HTTP, la latence et la disponibilité.

L'objectif serait de détecter les incidents plus rapidement et de faciliter leur résolution.

### Résilience et haute disponibilité

- Passer la base RDS en Multi-AZ.
- Mettre en place des Pod Disruption Budgets.
- Répartir les pods sur différents nœuds et zones de disponibilité.
- Ajouter des mécanismes de timeout, de retry et de Circuit Breaker.
- Tester la perte d'un pod, d'un nœud et de la base de données.
- Tester la restauration des sauvegardes.

### Scalabilité

- Finaliser et tester le HPA.
- Mettre en place Karpenter pour le scaling des nœuds.
- Réaliser des tests de charge avec k6.
- Optimiser les ressources CPU et mémoire.
- Optimiser les connexions à PostgreSQL.

### Sécurité

- Configurer HTTPS avec AWS Certificate Manager.
- Ajouter une authentification applicative.
- Mettre en place AWS WAF.
- Renforcer les permissions IAM.
- Mettre en place des NetworkPolicies Kubernetes.
- Intégrer External Secrets Operator pour automatiser la synchronisation des secrets.
- Utiliser un compte PostgreSQL dédié à l'application avec des permissions limitées.

### CI/CD

- Ajouter davantage de tests unitaires et fonctionnels.
- Automatiser la validation des manifests Kubernetes.
- Mettre en place un rollback automatique en cas d'échec.
- Séparer les environnements DEV, STAGING et PROD.
- Mettre en place des déploiements Canary ou Blue/Green.
- Étudier une approche GitOps avec Argo CD.
- Ajouter un pipeline dédié à la validation du code Terraform.

### Pratiques SRE

Je souhaiterais également définir des objectifs de fiabilité mesurables.

| Indicateur | Objectif proposé |
|---|---|
| Disponibilité mensuelle | 99,9 % |
| Temps de réponse API p95 | Moins de 500 ms |
| Taux d'erreurs HTTP 5xx | Moins de 0,1 % |
| Temps de récupération après un échec de déploiement | Moins de 15 minutes |

Ces objectifs restent à valider à partir de mesures réelles.

Je mettrais également en place des Runbooks, des procédures de gestion des incidents, un Error Budget et des Postmortems.

### Optimisation des coûts

- Configurer AWS Budgets et des alertes de consommation.
- Optimiser le dimensionnement des instances EC2 et RDS.
- Définir une politique de rétention des logs et des images Docker.
- Supprimer les ressources inutilisées.
- Étudier l'utilisation d'instances Spot pour les workloads compatibles.

## 14. Limites actuelles

Certains choix ont été faits pour respecter la contrainte de temps et limiter les coûts de l'environnement de démonstration.

Les principales limites sont :

- Une base de données RDS en Single-AZ.
- Une seule NAT Gateway.
- Un accès public en HTTP.
- Une observabilité encore limitée.
- Pas de rollback automatique.
- Pas de tests de charge approfondis.
- Pas de scaling automatique des nœuds.

Ces limites ont été identifiées et constituent les prochaines étapes d'évolution du projet.

## 15. Nettoyage de l'infrastructure

Une fois la démonstration terminée, l'infrastructure pourra être supprimée afin d'éviter des coûts AWS supplémentaires.

La suppression devra être réalisée après vérification des Load Balancers, des images ECR, de la protection RDS et des besoins de conservation des sauvegardes.

Le plan de suppression Terraform devra être vérifié avant toute exécution.

## 16. Conclusion

Ce projet m'a permis de mettre en place une application conteneurisée sur AWS, avec une infrastructure gérée par Terraform et une chaîne CI/CD automatisée avec GitHub Actions.

Ma priorité était de livrer une application fonctionnelle dans le temps imparti, tout en construisant une architecture maintenable et évolutive.

Dans une démarche SRE, le déploiement de l'application n'est que la première étape. L'objectif est ensuite de garantir sa disponibilité, sa fiabilité, sa sécurité et sa capacité à évoluer en fonction des besoins.