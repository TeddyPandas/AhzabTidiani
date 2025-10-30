# Revue fonctionnelle et workflows détaillés — AhzabTidiani

But
- Documenter précisément les fonctionnalités implémentées dans le code (d'après le dossier lib/models) et décrire pas‑à‑pas les workflows opérationnels sans erreur pour la gestion des campagnes, souscriptions multi‑tâches, suivi utilisateur et services associés.

Sources analysées
- Modèles : lib/models/{campaign.dart, task.dart, user_campaign.dart, user_task.dart, user.dart, badge.dart, silsila*.dart, wazifa_place.dart}
- Providers / Services & UI clés : lib/providers/*, lib/services/*, lib/screens/*, lib/widgets/*

Résumé global
- L'application est structurée en agents (UI, Campaign, User Dashboard, Social, Geolocation, Content, Technical, Recommendation, Database).
- Les modèles décrivent les entités essentielles : Campaign, Task, UserCampaign, UserTask, Profile/User, Badge, Silsila, WazifaPlace.
- Flux principal implémenté : création de campagne (UI) → stockage DB (CampaignService) → découverte (Discover screen) → souscription multi‑tâches (SubscribeDialog) → exécution atomique via RPC register_and_subscribe → user_tasks créés → suivi et complétion dans Dashboard.

Modèles et champs (dérivés du dossier lib/models)
- Campaign
  - id, name, description, startDate, endDate, createdById, createdByName, tasks: List<Task>, category, isPublic, accessCode, isWeekly, createdAt, updatedAt.
  - Rôle : conteneur logique; tasks embarquent les objectifs de la campagne.
- Task
  - id, name, totalNumber, remainingNumber, dailyGoal, createdAt, updatedAt.
  - Rôle : unité mesurable d'un objectif (ex. istighfar2 avec 124000).
- UserCampaign
  - id, userId, campaignId, joinedAt.
  - Rôle : lien d’inscription entre user et campaign.
- UserTask
  - id, userId, taskId, subscribedQuantity, completedQuantity, isCompleted, createdAt, updatedAt, completedAt.
  - Rôle : suivi individuel des engagements (ex. je prends 1000 sur task X).
- User / Profile
  - id (auth.user id), displayName, autres métadonnées.
- Badge, Silsila, WazifaPlace : données annexes pour récompenses, hiérarchie spirituelle et lieux.

Workflows détaillés (étapes, fichiers impliqués, validations)

1) Création d’une campagne (auteur)
- UI : CreateCampaignScreen + widgets/campaign_form.dart & task_form/task_dialog.
  - L’utilisateur saisit nom, dates, visibilité, tâches (nom + totalNumber + dailyGoal).
- Client : construit Campaign + List<Task> (task.remainingNumber = totalNumber).
- Service : CampaignService.createCampaign (à implémenter si absent) effectue :
  - INSERT INTO campaigns (created_by = auth.current_user.id, fields...)
  - INSERT INTO tasks (campaign_id, total_number, remaining_number = total_number)
- Validations critiques :
  - startDate <= endDate
  - totalNumber > 0 pour chaque task
  - created_by doit être UUID valide (utiliser Supabase auth.currentUser.id)
- Fichiers :
  - UI : lib/screens/create_campaign_screen.dart, lib/widgets/campaign_form.dart, lib/widgets/task_dialog.dart
  - Service : lib/services/campaign_service.dart

2) Découverte & affichage des campagnes
- UI : DiscoverCampaignsScreen lit campaignProvider (doit charger via CampaignService.getCampaigns()).
- CampaignService.getCampaigns() :
  - SELECT campaigns + optionally JOIN profiles(display_name) as creator_name.
  - SELECT tasks WHERE campaign_id = campaign.id et map en Task.fromJson.
- UI affiche : name, dates, creator_name, category, bouton Subscribe/Details.
- Remarque : s'assurer que campaign.tasks est rempli — sinon SubscribeDialog sera vide.
- Fichiers : lib/screens/discover_campaigns_screen.dart, lib/screens/campaign_details_screen.dart, lib/widgets/task_list.dart

3) Souscription multi‑tâches (utilisateur) — implementation safe (recommandée)
- UI : SubscribeDialog (lib/widgets/subscribe_dialog.dart)
  - Montre la liste des tasks de la campagne avec remainingNumber visible.
  - Permet de cocher plusieurs tasks et saisir quantité par tâche (validation quantity > 0 && <= remainingNumber).
- Client : reçoit Map<taskId,int> selections.
- Service atomique (fortement recommandé) : RPC Postgres `register_and_subscribe(p_user_id uuid, p_campaign_id uuid, p_tasks jsonb)` :
  - Dans une transaction :
    - INSERT INTO user_campaigns ON CONFLICT DO NOTHING.
    - Pour chaque {task_id, quantity} :
      - UPDATE tasks SET remaining_number = remaining_number - qty WHERE id = task_id AND remaining_number >= qty RETURNING * ;
      - Si not found → RAISE EXCEPTION (rollback).
      - INSERT INTO user_tasks with subscribed_quantity = qty.
  - Retour : json { ok:true } ou erreur descriptive.
- Appel Dart : UserCampaignTaskService.registerAndSubscribe(...) via supabase.rpc('register_and_subscribe', params: {...})
  - Validation local UUIDs (userId, campaignId, taskIds) pour éviter 22P02.
  - Gestion d'erreurs : capter PostgrestException et afficher message (Snackbar).
- Résultat attendu :
  - Atomicité garantie, pas de sur‑souscription.
  - user_campaigns et user_tasks créés, tasks.remaining_number décrémenté.
- Fichiers :
  - UI : lib/widgets/subscribe_dialog.dart, lib/screens/discover_campaigns_screen.dart, lib/screens/campaign_details_screen.dart
  - Service RPC : SQL côté Supabase (supabase/sql/register_and_subscribe.sql)
  - Dart : lib/services/user_campaign_task_service.dart

4) Suivi & complétion des tâches (Dashboard)
- Provider : userCampaignsProvider / user_contribution_provider (lit user_campaigns et user_tasks).
- UI : DashboardScreen affiche deux sections : Created campaigns / Subscribed campaigns.
  - Pour chaque user_task : montrer subscribedQuantity, completedQuantity, checkbox ou bouton "Mark progress".
- Actions :
  - Mark progress : appeler UserCampaignTaskService.markProgress(userId, userTaskId, delta) ou markComplete(userTaskId) :
    - Server-side : UPDATE user_tasks SET completed_quantity = completed_quantity + delta, is_completed = (completed_quantity >= subscribed_quantity)
    - Optionnel : si user atteint son quota, déclencher notification/badge.
- Fichiers :
  - lib/screens/dashboard_screen.dart, lib/providers/user_campaign_provider.dart, lib/services/user_campaign_task_service.dart

5) Notifications & rappels
- Services : notification_service.dart + campaign_reminder_service.dart
  - Important : appeler tz.initializeTimeZones() avant d’utiliser tz.TZDateTime.from(...) (sinon problèmes horaires).
  - Schedule reminders on subscription or campaign start/end.
- Fichiers : lib/services/notification_service.dart, lib/services/campaign_reminder_service.dart

6) Recherche / filtres / creator display
- CampaignService.getCampaigns() doit supporter params (q, category, onlyPublic).
- UI : DiscoverCampaignsScreen search bar + filters that call provider methods setFilter/setSort.
- Ensure creator display by joining profiles.display_name when fetching campaigns.

7) Sécurité, RLS & policies
- Définir RLS policies pour :
  - profiles: only owner can update their profile.
  - user_tasks: insert allowed via RPC or if auth.uid() == user_id.
  - tasks: updates to remaining_number must be restricted to RPC only.
- Recommander d’exposer seulement RPC pour opérations métier sensibles.

Data flow résumé (end‑to‑end)
- UI (SubscribeDialog) → Provider/Handler → UserCampaignTaskService.registerAndSubscribe(...) → supabase.rpc('register_and_subscribe') → Postgres transaction (INSERT user_campaigns, UPDATE tasks, INSERT user_tasks) → retour success/exception → Provider refresh → UI update.

Erreurs communes & diagnostics
- 22P02 invalid input syntax for type uuid : cause typique = userId/campaignId/taskId null ou non‑UUID → Ajouter validation côté client (regex UUID) et logger Supabase.instance.client.auth.currentUser?.id.
- Campaign.tasks vide dans UI : vérifier que CampaignService.getCampaigns() remplit bien tasks à partir de la table tasks.
- Race conditions si RPC non utilisé : éviter updates séquentiels côté client; utiliser RPC ou UPDATE ... WHERE remaining_number >= qty RETURNING * pour atomicité.

Tests manuels à effectuer
- Seed DB (script fourni) → vérifier campagnes et tasks existants.
- Tester subscribe happy path : sélection de tâches validées → check user_campaigns/user_tasks/remaining_number.
- Tester subscribe fail path : quantity > remaining → RPC doit renvoyer erreur et rien doit être modifié.
- Tester multi‑user concurrency (staging) : plusieurs souscriptions simultanées pour voir comportement.

Priorités de développement (ordre recommandé)
1. Déployer RPC register_and_subscribe sur Supabase.
2. Uniformiser modèles Task/Campaign (camelCase) et s’assurer que CampaignService les remplit.
3. Valider currentUserIdProvider et empêcher appels RPC avec userId null.
4. Remplacer mocks par services réels (campaignProvider → CampaignService.getCampaigns()).
5. Implémenter markProgress/markComplete et UI correspondante.
6. Mettre en place RLS et tests d’intégration.

Annexes — fichiers clés (chemin relatif)
- Modèles : lib/models/{campaign.dart, task.dart, user_campaign.dart, user_task.dart, user.dart, badge.dart, silsila*.dart, wazifa_place.dart}
- Services : lib/services/{campaign_service.dart, user_campaign_service.dart, user_campaign_task_service.dart, notification_service.dart, campaign_reminder_service.dart}
- Providers : lib/providers/{campaign_provider.dart, campaign_providers.dart, user_campaign_provider.dart, user_contribution_provider.dart}
- UI : lib/screens/{discover_campaigns_screen.dart, campaign_details_screen.dart, create_campaign_screen.dart, dashboard_screen.dart}
- Widgets : lib/widgets/{subscribe_dialog.dart, task_list.dart, task_form.dart, campaign_form.dart, campaign_progress_bar.dart}

Si tu veux, j’applique les patches suivants en priorité :
- Implémenter createCampaign dans CampaignService et brancher campaignProvider sur CampaignService.getCampaigns().
- Ajouter markProgress dans UserCampaignTaskService et UI checkbox dans Dashboard.
- Déployer SQL RPC (fichier SQL prêt) et tester le flux end‑to‑end.
