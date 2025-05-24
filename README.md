# Zikr App

## About The Project

Zikr App is a Flutter-based mobile application designed to help users engage in Zikr (remembrance of God) through individual practice and collaborative campaigns. The app aims to provide a comprehensive platform for users to track their Zikr, participate in group goals, discover Wazifa places, and manage their spiritual activities. Key functionalities include user authentication via Gmail, creating and joining Zikr campaigns, tracking daily progress, and finding nearby locations for Wazifas.

## Features

The Zikr App offers a range of features to support users in their spiritual practices:

*   **User Authentication:**
    *   Secure sign-up and sign-in using Gmail accounts, leveraging Firebase Authentication.
    *   Personalized user profiles to track progress and manage settings.

*   **Zikr Campaigns:**
    *   Create new Zikr campaigns with specific goals and descriptions.
    *   Join existing campaigns initiated by other users.
    *   Track collective progress towards campaign targets.
    *   Share campaign details and invite others to participate.
    *   QR code generation for easy campaign sharing and joining.

*   **Daily Zikr Tracking:**
    *   Log daily Zikr counts for various remembrances.
    *   View Zikr history and streaks using an interactive calendar (`table_calendar`).
    *   Set personal goals and monitor consistency.

*   **Wazifa Place Finder:**
    *   Discover nearby places suitable for Wazifas (supplications) using Google Maps integration.
    *   View details of Wazifa places, potentially including user-submitted information.
    *   Ability for users to contribute by adding new Wazifa places.

*   **Badges and Achievements:**
    *   Earn badges for achieving milestones, completing campaigns, or maintaining streaks.
    *   View collected badges in the user profile.

*   **Task Management:**
    *   Create and manage personal spiritual tasks or goals related to Zikr and other practices.

*   **Profile Management:**
    *   View and manage user profile information.
    *   Access personal statistics, achievements, and settings.

*   **Notifications and Reminders:**
    *   Set reminders for daily Zikr practices.
    *   Receive notifications about campaign updates and progress.
    *   Utilizes `flutter_local_notifications` for timely alerts.

*   **Sharing:**
    *   Share campaign progress, completed goals, or earned badges with others via `share_plus`.

*   **Wearable Integration:**
    *   Basic integration with wearable devices (details to be confirmed from `wearable_service.dart` if necessary, but for now, a general mention is sufficient).

*   **Data Persistence:**
    *   User data, campaign details, and progress are securely stored using Supabase as the primary backend database.
    *   Firebase is used for authentication and potentially other cloud functionalities.

## Getting Started

To get a local copy up and running, follow these simple steps.

### Prerequisites

*   Flutter SDK: Make sure you have Flutter installed. For installation instructions, see the [Flutter official documentation](https://flutter.dev/docs/get-started/install).
*   Firebase Account: For authentication and potentially other services.
*   Supabase Account: For the backend database.

### Installation

1.  Clone the repo:
    ```sh
    git clone https://github.com/your_username/zikr_app.git
    ```
2.  Navigate to the project directory:
    ```sh
    cd zikr_app
    ```
3.  Install Flutter packages:
    ```sh
    flutter pub get
    ```
4.  Set up environment variables:
    *   Create a `.env` file in the root of the project.
    *   Add your Supabase URL, Supabase Anon Key, and any other required Firebase configuration details to the `.env` file. Example:
        ```env
        SUPABASE_URL=your_supabase_url
        SUPABASE_ANON_KEY=your_supabase_anon_key
        # Add other Firebase keys if necessary
        ```
5.  Run the app:
    ```sh
    flutter run
    ```

## Technologies Used

This project utilizes a variety of modern technologies to deliver its features:

*   **Frontend:**
    *   [Flutter](https://flutter.dev/): For building natively compiled applications for mobile, web, and desktop from a single codebase.
    *   [Riverpod](https://riverpod.dev/): For state management.
    *   [GoRouter](https://pub.dev/packages/go_router): For declarative routing.
*   **Backend & Database:**
    *   [Supabase](https://supabase.io/): As the primary backend database (PostgreSQL) with auto-generated APIs.
    *   [Firebase](https://firebase.google.com/): For user authentication (Gmail Sign-In) and potentially other cloud services.
*   **Key Libraries & Packages:**
    *   `google_maps_flutter`: For map integration in Wazifa Place Finder.
    *   `table_calendar`: For displaying Zikr history and streaks.
    *   `flutter_local_notifications`: For scheduling local notifications and reminders.
    *   `share_plus`: For sharing content with other apps.
    *   `qr_flutter`: For generating QR codes for campaigns.
    *   `geolocator`: For accessing device location for the Wazifa Place Finder.
    *   `image_picker`: For allowing users to pick images (e.g., for profiles or Wazifa places).
    *   `cached_network_image`: For efficiently loading and caching network images.
    *   `flutter_dotenv`: For managing environment variables.
    *   `wear`: For basic wearable device integration.
    *   `intl`: For internationalization and localization.
    *   `cupertino_icons`: For iOS-style icons.
    *   `uuid`: For generating unique identifiers.
