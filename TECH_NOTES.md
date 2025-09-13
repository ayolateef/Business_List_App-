TECH_NOTES.md
Architecture
This mini-app follows a feature-based folder structure and uses the Repository Pattern for separation of concerns. The architecture is layered as follows:

UI Layer: BusinessListScreen, BusinessDetailScreen, and BusinessCard handle rendering with Provider for state.
State Management: BusinessProvider manages state using ChangeNotifierProvider, optimized with Consumer to avoid unnecessary rebuilds.
Repository Layer: BusinessRepository handles data fetching (mock API via local JSON) and persistence (Hive).
Domain Model: Business class normalizes the messy JSON keys (biz_name, bss_location, contct_no) into clean, typed properties.

Key Features

State Management: Uses Provider for fetching, searching, and managing loading/error/empty states.
Networking: Simulates API with local JSON using Dio (ready for real API integration with interceptors).
Persistence: Stores businesses in Hive for offline access.
UI: Responsive with flutter_screenutil. BusinessCard is reusable via generics for other models (e.g., ServiceCard).
Error Handling: Comprehensive try-catch blocks, retry button, and fallback to cached data on network failure.

Trade-offs

Hive vs. SharedPreferences: Chose Hive for structured data storage over SharedPreferences (better for key-value pairs) due to the need for offline list persistence. If the dataset grows, a database like sqflite might be considered.
Local JSON vs. Real API: Used local JSON to meet the test requirements, but the Dio-based setup is ready for real API calls with interceptors for auth/retry.
Search Logic: Implemented simple client-side filtering for demo purposes. For large datasets, server-side search with debouncing would be better.

Potential Issues in 6 Months

Issue: Memory leaks from unclosed Hive boxes or excessive Provider listeners.
Mitigation: Ensured Hive initialization is done once and used Consumer for selective rebuilds. In production, I'd add dispose methods and use Flutter DevTools to profile memory usage.

Improvements with More Time

Add unit tests for BusinessRepository and widget tests for BusinessCard.
Implement Dio interceptors for token handling and retries.
Add animations (e.g., fade-in for list items) using AnimatedBuilder.
Support pull-to-refresh with RefreshIndicator.

GitHub Repo

Link: [Placeholder for GitHub repo]
Commit History:
Initial scaffold with folder structure and main app setup.
Added BusinessProvider and BusinessRepository with mock data.
Implemented UI with BusinessListScreen and BusinessCard.
Added Hive persistence and search functionality.


