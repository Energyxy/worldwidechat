# 🛡️ Zylo Risk Assessment Report
**Date:** 2025-12-03
**Status:** CRITICAL

## 1. Translation System: The "Cost Explosion" Race Condition
**Severity:** HIGH
**Location:** `lib/Services/translation_service.dart` & `functions/src/index.ts`

### The Issue
The current translation logic relies on the *client* to trigger translations.
1. User A sends a message in English.
2. 50 Users (Spanish speakers) receive the message.
3. All 50 clients check `message.translations['es']`. It is empty.
4. All 50 clients simultaneously call `translateText` Cloud Function.
5. Google Translate API is billed 50 times for the same text.
6. Firestore receives 50 write operations to update the same message document with the same translation.

### The Fix (Architecture)
*   **Move to Backend Trigger:** The `onMessageCreated` Cloud Function should handle translation.
*   **User Preferences:** Store user language preferences in `users/{uid}/roomPrefs/{roomId}`.
*   **Batching:** The function detects which languages are needed by active users in that room and translates once per language.

## 2. Firestore Write Hotspots
**Severity:** MEDIUM
**Location:** `functions/src/index.ts` (Lines 118-123)

### The Issue
Every single message triggers a write to the parent `room` document to update `lastMessage` and `lastMessageAt`.
*   Firestore has a hard limit of ~1 write per second per document.
*   A busy room with >1 message/sec will cause these function executions to fail or contend, leading to "Hotspotting" errors.

### The Fix
*   **Throttling:** Only update `lastMessage` if the current `lastMessageAt` is older than X seconds (e.g., 5s).
*   **Sharding:** For extremely large rooms, use a distributed counter (future proofing).

## 3. Security Rules Vulnerabilities
**Severity:** CRITICAL
**Location:** `firestore.rules`

### Vulnerability A: Public Room Vandalism
*   **Code:** `allow update: if isSignedIn()` (Line 101)
*   **Impact:** Any logged-in user can rename ANY room or change its metadata.
*   **Fix:** Restrict updates to room creators or admins.

### Vulnerability B: Insecure Rate Limiting
*   **Code:** `isNotRateLimited()` (Line 26) relies on reading `users/{uid}`.
*   **Impact:** The rules check a value (`lastMessageTime`) but *do not enforce that it gets updated*. A malicious client can simply send messages without updating their own `lastMessageTime`, bypassing the limit entirely.
*   **Fix:** Rate limiting must be enforced by Cloud Functions or by requiring a batched write that includes the timestamp update (complex to enforce in rules).

## 4. Client-Side Performance
**Severity:** LOW (for now)
**Location:** `lib/main.dart`

### The Issue
The `ListView.builder` in `ChatPage` (Line 378) renders all messages. As history grows, this will consume memory.
*   **Fix:** Implement pagination (infinite scroll).
