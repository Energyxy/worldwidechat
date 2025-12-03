# Backend Deployment Guide

## Prerequisites
- Firebase CLI installed: `npm install -g firebase-tools`
- Logged in: `firebase login`
- Project selected: `firebase use garrio-dad0f`

## Step 1: Deploy Firestore Rules and Indexes

```bash
firebase deploy --only firestore:rules,firestore:indexes
```

**Expected Output**:
```
✔ Deploy complete!
✔ firestore: rules deployed successfully
✔ firestore: indexes deployed successfully
```

> **Note**: Index creation takes 5-15 minutes. Monitor at:
> https://console.firebase.google.com/project/garrio-dad0f/firestore/indexes

## Step 2: Install Flutter Dependencies

```bash
flutter pub add crypto
flutter pub add cloud_functions
```

## Step 3: Deploy Cloud Functions

```bash
firebase deploy --only functions
```

**Expected Output**:
```
✔ functions[translateText(us-central1)] Successful update operation.
✔ functions[sanitizeMessage(us-central1)] Successful create operation.
✔ functions[onMessageCreated(us-central1)] Successful create operation.
✔ functions[onDmMessageCreated(us-central1)] Successful create operation.
```

## Step 4: Verify Deployment

### Check Firestore Rules
```bash
firebase firestore:rules:list
```

### Check Functions
```bash
firebase functions:list
```

### Test Security Rules
1. Sign out of the app
2. Try to access any data (should fail)
3. Sign in
4. Try to edit another user's profile (should fail)

### Test Message Sanitization
1. Send a message with HTML: `<script>alert('test')</script>`
2. Verify it displays as plain text

## Rollback (if needed)

```bash
# Rollback functions
firebase functions:delete sanitizeMessage
firebase functions:delete onMessageCreated
firebase functions:delete onDmMessageCreated

# Rollback rules (restore previous version in Firebase Console)
```

## Success Criteria

✅ All 4 functions deployed
✅ Firestore rules active (check Firebase Console)
✅ Indexes building/complete (check Firebase Console)
✅ App still works with new security rules
✅ Messages are sanitized (no HTML execution)
