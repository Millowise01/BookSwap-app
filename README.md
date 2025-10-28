# BookSwap-app

A Flutter mobile application for students to swap textbooks with Firebase backend integration.

## Features

- **Authentication**: Email/password signup with email verification
- **Book Listings**: CRUD operations for textbook listings
- **Real-time Swap System**: Initiate and manage book swap requests
- **State Management**: Provider pattern for reactive UI updates
- **Image Upload**: Firebase Storage integration for book cover images
- **Chat System**: Basic chat interface for swap communications

## Setup Instructions

1. **Firebase Configuration**:
   - Create a new Firebase project
   - Enable Authentication (Email/Password)
   - Enable Firestore Database
   - Enable Storage
   - Replace placeholder values in `firebase_options.dart` and `google-services.json`

2. **Flutter Setup**:
   ```bash
   flutter pub get
   flutter run
   ```

## Database Schema

### Collections:
- **users**: User profile information
- **books**: Book listings with swap status
- **swaps**: Swap request tracking

### Swap States:
- Active: Available for swapping
- Pending: Swap request initiated
- Accepted: Swap approved
- Rejected: Swap declined

## Architecture

- **Models**: Data structures for User, Book, and Swap
- **Providers**: State management using Provider pattern
- **Screens**: UI components with real-time Firebase integration
- **Services**: Firebase authentication and database operations