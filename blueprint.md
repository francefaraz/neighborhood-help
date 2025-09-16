# Project Blueprint

## Overview

This project is a Flutter application that will serve as a neighborhood help board. It will allow users to post requests for help and for other users to offer their assistance.

## Features Implemented

*   **Firebase Setup:** The project is configured to use Firebase for both web and Android platforms.
*   **User Authentication:** Users can sign in with their Google accounts.
*   **Theming:** The app has a modern and clean theme with both light and dark modes.
*   **Help Board UI:** A screen that displays a list of help requests from Firestore in real-time.
*   **Post a Request:** A screen that allows users to create new help requests and save them to Firestore, with input validation and error handling.
*   **Navigation:** Basic navigation between the login, help board, and post request screens.
*   **Offer Help:** Functionality for users to offer help on a request, which is then stored in a sub-collection in Firestore.
*   **Refined UI:** The help request cards now display more information, including the requester's name, a timestamp, an offer count, and a user avatar. The requests are also ordered by timestamp.
*   **User Profiles:** A screen that displays user information, including their name, email, and lists of their posted requests and offers.

## Future Enhancements

*   **Notifications:** Implement push notifications to alert users when someone offers to help with their request, or when a new request is posted in their area.
*   **Categorization and Filtering:** Allow users to categorize their help requests (e.g., "Yard Work," "Transportation," "Childcare") and filter the help board by category.
*   **In-app Chat:** Add a chat feature to allow users to communicate directly with each other after an offer of help has been accepted.
*   **Request Completion and Reviews:** Implement a system for requesters to mark their requests as complete and to leave a review for the user who helped them.
*   **Map View:** Display help requests on a map to make it easier for users to find requests in their immediate vicinity.
