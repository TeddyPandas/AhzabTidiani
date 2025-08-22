Ce document décrit les principaux agents (modules fonctionnels) qui composent l'écosystème AhzabTidiani. Chaque agent a des responsabilités distinctes et interagit avec les autres pour créer une expérience utilisateur holistique et intégrée, conformément à la vision du projet.
1. Agent d'Interface Utilisateur (UI/UX Agent)

    Responsabilité : Gérer l'intégralité de l'expérience visuelle et interactive de l'utilisateur. Cet agent est le point d'entrée de l'application.
    Fonctionnalités Clés :
        Présenter une interface simple, épurée et apaisante (palette vert, blanc, mauve).
        Assurer la navigation intuitive entre les campagnes, le profil, les groupes et les événements.
        Garantir l'accessibilité (multi-langues, thèmes à contraste élevé, support pour lecteurs d'écran, commandes vocales).
        Afficher les données en temps réel (progression des campagnes, notifications).
        Fournir des widgets d'accès rapide pour le suivi de la progression.
    Interactions :
        Communique avec tous les autres agents via une API pour afficher les données et envoyer les actions de l'utilisateur.

2. Agent de Gestion des Campagnes (Campaign Management Agent)

    Responsabilité : Constitue le cœur de l'application. Il gère le cycle de vie complet des campagnes de "zikr" et autres pratiques spirituelles.
    Fonctionnalités Clés :
        Création de campagnes (publiques/privées) avec nom, description, dates, et tâches associées (ex: "istighfar" avec un objectif de 100 000).
        Gestion de la participation : inscription, attribution d'une partie d'une tâche ("Je prends 1000").
        Mise à jour en temps réel des compteurs de progression collectifs.
        Gestion des campagnes récurrentes et des modèles (potentiellement premium).
    Interactions :
        UI/UX Agent : Pour afficher les campagnes et la progression.
        User Dashboard Agent : Pour lier les campagnes aux utilisateurs qui les créent ou les rejoignent.
        Database Agent : Pour stocker toutes les données relatives aux campagnes.
        Notification Agent : Pour envoyer des rappels d'échéance ou de complétion.

3. Agent de Tableau de Bord Utilisateur (User Dashboard Agent)

    Responsabilité : Gérer l'espace personnel de chaque utilisateur, son identité, sa progression et ses accomplissements.
    Fonctionnalités Clés :
        Authentification (via Gmail) et gestion de profil (nom, e-mail, chaîne initiatique, etc.).
        Tableau de bord centralisé des campagnes rejointes et créées.
        Suivi des tâches personnelles et marquage comme "terminées".
        Génération de statistiques visuelles (graphiques) et de jalons de réussite (streaks, certificats).
    Interactions :
        Database Agent : Pour sauvegarder les informations de profil et de progression.
        Campaign Management Agent : Pour récupérer les informations sur les campagnes de l'utilisateur.
        Social Agent : Pour gérer les listes d'amis et les interactions sociales du profil.

4. Agent Social (Social Agent)

    Responsabilité : Tisser le lien communautaire en gérant toutes les interactions sociales au sein de la plateforme.
    Fonctionnalités Clés :
        Système de suivi ("Follow").
        Création et gestion de groupes (familles, communautés) avec des campagnes dédiées.
        Animation des campagnes via des commentaires et des encouragements.
        Gestion des classements (leaderboards) axés sur la participation collective.
        Partage des accomplissements sur les réseaux sociaux.
    Interactions :
        User Dashboard Agent : Pour lier les interactions aux profils utilisateurs.
        Campaign Management Agent : Pour intégrer les fonctionnalités sociales au sein des campagnes.
        Notification Agent : Pour alerter les utilisateurs des nouvelles interactions.

5. Agent de Géolocalisation (Geolocation Agent)

    Responsabilité : Ancrer l'expérience numérique dans le monde physique en gérant les lieux et événements locaux.
    Fonctionnalités Clés :
        Base de données de lieux de pratique (mosquées, centres) avec recherche à proximité.
        Permettre aux utilisateurs d'ajouter et de décrire de nouveaux lieux.
        Créer un répertoire d'événements religieux locaux, filtrable par localisation.
    Interactions :
        UI/UX Agent : Pour afficher les cartes et les listes de lieux/événements.
        Database Agent : Pour stocker les informations sur les lieux et événements.

6. Agent de Contenu et d'Enrichissement (Content Agent)

    Responsabilité : Fournir la matière spirituelle qui donne de la profondeur à l'application, au-delà de la simple gestion de tâches.
    Fonctionnalités Clés :
        Gérer une bibliothèque de Zikr/Douas (textes, traductions, sources).
        Proposer des sessions audio guidées (Hadara, Wazifa).
        Gérer la fonction "Intention" (Niyyah) pour permettre une personnalisation spirituelle.
    Interactions :
        Campaign Management Agent : Pour lier des pratiques de la bibliothèque à des tâches de campagne.
        UI/UX Agent : Pour afficher la bibliothèque et le lecteur audio.
        Database Agent : Pour stocker tout le contenu spirituel.

7. Agent Technique (Technical Agent)

    Responsabilité : Gérer les services de fond, les intégrations externes et la communication non-visuelle avec l'utilisateur.
    Fonctionnalités Clés :
        Notifications Push : Envoi de rappels (campagnes, social, personnalisables).
        Intégrations API : Connexion à des services externes pour récupérer, par exemple, les heures de prière.
        Gestion du mode hors ligne : Assurer la synchronisation des données lorsque la connexion est rétablie.
        Sécurité et Modération : Mettre en œuvre les politiques pour garantir un environnement sûr.
    Interactions :
        Interagit avec presque tous les autres agents pour déclencher des notifications ou fournir des données externes.

8. Agent de Recommandation (Recommendation Agent)

    Responsabilité : Personnaliser l'expérience en suggérant du contenu et des connexions pertinentes à l'utilisateur.
    Fonctionnalités Clés :
        Analyser l'activité passée de l'utilisateur.
        Suggérer des campagnes publiques susceptibles de l'intéresser.
        Suggérer des utilisateurs ou des groupes à suivre.
        Adapter le parcours d'intégration aux objectifs initiaux de l'utilisateur.
    Interactions :
        User Dashboard Agent & Campaign Agent : Pour collecter les données sur l'activité.
        UI/UX Agent : Pour afficher les recommandations à l'utilisateur.

9. Agent de Base de Données (Database Agent)

    Responsabilité : Assurer la persistance, l'intégrité et la sécurité de toutes les données générées par les utilisateurs et l'application. C'est le socle sur lequel reposent tous les autres agents.
    Interactions :
        Répond aux requêtes de lecture, d'écriture, de mise à jour et de suppression de tous les autres agents.