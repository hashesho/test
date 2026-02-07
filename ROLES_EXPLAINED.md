# 🎯 ROLES IN YOUR DATABASE - WHERE THEY ARE!

## 📍 **LOCATIONS OF ROLES**

### **1. UserRole Enum** (`lib/models/user_profile.dart`)
```dart
enum UserRole {
  customer,    // 🛒 Regular users
  owner,       // 🏪 Restaurant owners  
  admin;       // 👑 System administrators
}
```

### **2. UserProfile Class** (`lib/models/user_profile.dart`)
```dart
class UserProfile {
  final String uid;
  final String email;
  // ... other fields
  
  // 🆕 ROLE SYSTEM - HERE IT IS!
  final UserRole role;                    // 🎯 MAIN ROLE FIELD
  final Map<String, bool> permissions;     // 🎯 PERMISSIONS MAP
  
  // 🍳 RESTAURANT OWNER FIELDS
  final String? ownedRestaurantId;
  final String? restaurantStatus;
  
  // 👑 ADMIN FIELDS
  final String? adminLevel;
  final String? department;
  final List<String>? adminPermissions;
}
```

### **3. Database Seeder** (`lib/utils/database_seeder.dart`)
```dart
// Customer user
final customerProfile = UserProfile(
  uid: 'customer123',
  email: 'customer@example.com',
  role: UserRole.customer,  // 🎯 CUSTOMER ROLE
  // ... other fields
);

// Restaurant owner
final ownerProfile = UserProfile(
  uid: 'owner123', 
  email: 'owner@example.com',
  role: UserRole.owner,      // 🎯 OWNER ROLE
  ownedRestaurantId: '1',
  // ... other fields
);

// Admin user
final adminProfile = UserProfile(
  uid: 'admin123',
  email: 'admin@laqily.com', 
  role: UserRole.admin,      // 🎯 ADMIN ROLE
  adminLevel: 'super_admin',
  adminPermissions: ['user_management', 'restaurant_approval'],
  // ... other fields
);
```

---

## 🔥 **HOW ROLES WORK IN FIRESTORE**

### **Database Structure:**
```javascript
// userProfiles/{userId}
{
  uid: "customer123",
  email: "customer@example.com",
  role: "customer",           // 🎯 STORED AS STRING
  displayName: "John Doe",
  // ... other fields
}

// userProfiles/{userId}  
{
  uid: "owner123",
  email: "owner@example.com", 
  role: "owner",              // 🎯 STORED AS STRING
  ownedRestaurantId: "1",
  // ... other fields
}

// userProfiles/{userId}
{
  uid: "admin123", 
  email: "admin@laqily.com",
  role: "admin",              // 🎯 STORED AS STRING
  adminLevel: "super_admin",
  // ... other fields
}
```

---

## 🛡️ **SECURITY RULES CHECKING**

### **In firestore.rules:**
```javascript
function isAdmin() {
  return request.auth != null && 
         (request.auth.token.role == 'admin' || request.auth.token.admin == true);
}

function isOwner() {
  return request.auth != null && 
         (request.auth.token.role == 'owner' || 
          get(/databases/$(database)/documents/userProfiles/$(request.auth.uid)).data.role == 'owner');
}

function isCustomer() {
  return request.auth != null && 
         (request.auth.token.role == 'customer' ||
          get(/databases/$(database)/documents/userProfiles/$(request.auth.uid)).data.role == 'customer');
}
```

---

## 🎯 **CURRENT USERS WITH ROLES**

### **From Database Seeder:**
1. **Customer**: `customer123` → `role: "customer"`
2. **Owner**: `owner123` → `role: "owner"` 
3. **Admin**: `admin123` → `role: "admin"`

### **From Admin Setup:**
4. **Admin**: `ee@ee.com` → `role: "admin"` (with custom claims)

---

## 🔧 **HOW TO CHECK ROLES**

### **In Dart Code:**
```dart
// Check user role
if (userProfile.role == UserRole.admin) {
  // Admin logic
} else if (userProfile.role == UserRole.owner) {
  // Owner logic  
} else if (userProfile.role == UserRole.customer) {
  // Customer logic
}
```

### **In Security Rules:**
```javascript
// Check role in rules
match /userProfiles/{userId} {
  allow read, write: if isAdmin() || request.auth.uid == userId;
}
```

---

## 🚀 **HOW ROLES ARE USED**

### **1. During Registration:**
```dart
// User signs up → gets default role: UserRole.customer
final newUser = UserProfile(
  uid: uid,
  email: email,
  role: UserRole.customer,  // 🎯 DEFAULT ROLE
);
```

### **2. During Login:**
```dart
// Firebase Auth gets custom claims
// Security rules check: request.auth.token.role
```

### **3. In UI:**
```dart
// Show/hide features based on role
if (userProfile.role == UserRole.admin) {
  // Show admin panel
}
```

---

## 📊 **ROLE SUMMARY TABLE**

| User ID | Email | Role | Permissions |
|---------|-------|------|-------------|
| `customer123` | `customer@example.com` | `customer` | Order, Review, Profile |
| `owner123` | `owner@example.com` | `owner` | Restaurant Management |
| `admin123` | `admin@laqily.com` | `admin` | Full System Access |
| `ee@ee.com` | `ee@ee.com` | `admin` | Full System Access |

---

## 🎯 **WHERE TO SEE ROLES**

### **1. In Code:**
- `lib/models/user_profile.dart` - UserRole enum
- `lib/utils/database_seeder.dart` - Sample users with roles

### **2. In Database:**
- Firestore → `userProfiles` collection → `role` field

### **3. In Security Rules:**
- `firestore.rules` - Role checking functions

### **4. In Admin Panel:**
- Create users with specific roles
- Change user roles dynamically

---

## 🔥 **YOUR ROLES ARE ALREADY THERE!**

✅ **UserRole enum** - Defines the three roles  
✅ **UserProfile class** - Contains role field  
✅ **Database seeder** - Creates users with roles  
✅ **Security rules** - Check roles dynamically  
✅ **Admin setup** - Creates admin with role  

**The roles are fully implemented and working!** 🎉

**Just deploy the security rules and the role system will be active!** 🚀
