# Campus Bulletin

## Project Overview:
Campus Bulletin is a Flutter-based application designed to provide a centralized platform for managing campus announcements. It allows an administrator to create, view, update, and delete announcements, making it easier to organize and share important campus information.

The application uses Firebase Cloud Firestore to store and manage announcement data.

## Project Objectives:
-To provide a centralized platform for managing campus announcements.  

-To allow the administrator to create, view, update, and delete announcements.  

-To store announcement information using Firebase Cloud Firestore.  


## Developer Information:
Student Name: Jasmine Ruiz  

Course: BSIT  

Section: G02  


## Features:
-Announcement Management: Create, view, update, and delete campus announcements.
-Announcement Details: View the complete information of individual announcements.
-Firebase Integration: Store and retrieve announcement data using Cloud Firestore.
-Sample Announcements: Includes predefined announcement data for demonstration purposes.
-Notification Service: Includes notification-related implementation using Firebase Messaging and Flutter Local Notifications. Notification delivery has not yet been fully tested.

## Technology Stack:
-Flutter – Application development framework.
-Dart – Programming language.
-Firebase Core – Firebase initialization and integration.
-Cloud Firestore – Database for storing and managing announcements.
-Firebase Messaging – Push messaging integration.
-Flutter Local Notifications – Local notification functionality.
-Intl – Date and time formatting.
-Material Design – User interface components.

## Project Structure
The following shows the organization of the application's source code:
![Project Structure](capstone_ruiz/screenshots/project-structure.png)

### Folder Description:
-data/ – Contains predefined sample announcement data.
-models/ – Contains the announcement data model.
-screens/ – Contains the application's user interface screens.
-services/ – Contains notification-related services.
-firebase_options.dart – Contains Firebase platform configuration.
-main.dart – Serves as the entry point of the application.

## Installation and Setup Instructions
### Prerequisites
Make sure the following are installed:
-Flutter SDK
-Dart SDK
-Android Studio or Visual Studio Code
-Git

## Installation
-Clone the repository:
*git clone https://github.com/jsmn761/CSIT284-Capstone-Ruiz.git*
-Navigate to the Flutter project directory:
*cd CSIT284-Capstone-Ruiz/capstone_ruiz*
-Install the dependencies:
*flutter pub get*
-Configure Firebase for your platform using the appropriate Firebase configuration files.
-Run the application:
*flutter run*

## Screenshots
 
### Welcome Screen
![Welcome Screen](capstone_ruiz/screenshots/welcome-screen.png)
 
### Announcement Screen
![Announcement Screen](capstone_ruiz/screenshots/announcement-screen.png)
 
### Announcement Details
![Announcement Details](capstone_ruiz/screenshots/announcement-details.png)
 
### Create Announcement
![Create Announcement](capstone_ruiz/screenshots/create-announcement.png)

## Application Architecture
-Campus Bulletin follows a modular project structure that separates the user interface, data models, sample data, and application services.
-The application uses Flutter for its user interface and Firebase Cloud Firestore for data storage.
-Announcement management controls are provided through the Create Announcement screen, while the corresponding CRUD operations are handled in the Announcement Screen.

## Known Limitations
-The application does not include a user authentication system.
-The application is designed for administrator use.
-Notification delivery has not yet been fully tested and verified.

## Future Improvements
-Implement and verify push notification delivery for new announcements.
-Introduce additional announcement management features.
-Improve announcement filtering and categorization.
-Add user authentication and role-based access if required in future versions.

#### Campus Bulletin
*Developed as part of the CSIT284 Platform-based Development (Mobile) Application Capstone Project.*