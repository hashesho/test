# 🔐 DYNAMIC USER PRIVILEGE SYSTEM

## 📋 OVERVIEW

This system uses **Firebase Custom Claims** and **Firestore Security Rules** to create a **dynamic, role-based access control** system. No hardcoded emails - completely dynamic!

---

## 🏗️ DATABASE STRUCTURE & PRIVILEGES

### 1. **userProfiles Collection**
```javascript
{
  uid: "user_id",
  email: "user@example.com", 
  role: "admin|owner|customer",  // 🎯 KEY FIELD
  displayName: "User Name",
  isActive: true,
  isVerified: true,
  createdAt: "timestamp",
  
  // Role-specific fields
  adminLevel: "super_admin",           // Admin only
  adminPermissions: ["users", "restaurants"], // Admin only
  restaurantId: "restaurant_id",       // Owner only
  deliveryAddresses: [...],            // Customer only
}
```

### 2. **restaurants Collection**
```javascript
{
  id: "restaurant_id",
  name: "Restaurant Name",
  ownerId: "owner_user_id",          // 🎯 OWNER CONTROL
  status: "active|pending|suspended",
  qrCodeUrl: "qr_code_url",
  // ... other fields
}
```

### 3. **orders Collection**
```javascript
{
  id: "order_id",
  userId: "customer_user_id",        // 🎯 CUSTOMER ACCESS
  restaurantId: "restaurant_id",
  status: "pending|preparing|ready|delivered",
  // ... other fields
}
```

### 4. **reviews Collection**
```javascript
{
  id: "review_id",
  userId: "customer_user_id",        // 🎯 CUSTOMER ACCESS
  restaurantId: "restaurant_id",
  rating: 1-5,
  // ... other fields
}
```

---

## 🔐 THREE-LEVEL PRIVILEGE SYSTEM

### 🥉 **LEVEL 1: ADMIN**
```javascript
// Firebase Custom Claims
{
  role: "admin",
  admin: true,
  permissions: ["users", "restaurants", "orders", "reviews", "settings"]
}

// Security Rules Access
isAdmin() = request.auth.token.role == 'admin' || request.auth.token.admin == true

// ✅ FULL ACCESS:
- Create/Read/Update/Delete ANY user profile
- Create/Read/Update/Delete ANY restaurant  
- Read/Update/Delete ANY order
- Read/Update/Delete ANY review
- Access adminLogs collection
- Access systemSettings collection
- Manage QR codes
- Full database analytics
```

### 🏪 **LEVEL 2: OWNER**
```javascript
// Firebase Custom Claims  
{
  role: "owner",
  restaurantId: "restaurant_id"
}

// Security Rules Access
isOwner() = request.auth.token.role == 'owner' || 
             get(/databases/$(database)/documents/userProfiles/$(request.auth.uid)).data.role == 'owner'

// ✅ RESTRICTED ACCESS:
- Create/Read/Update/Delete OWN restaurants only
- Read/Update/Delete menu items in OWN restaurants
- Read orders from OWN restaurants
- Read reviews of OWN restaurants
- Manage OWN restaurant QR codes
- Access OWN restaurant analytics
```

### 🛒 **LEVEL 3: CUSTOMER**
```javascript
// Firebase Custom Claims
{
  role: "customer"
}

// Security Rules Access  
isCustomer() = request.auth.token.role == 'customer' ||
               get(/databases/$(database)/documents/userProfiles/$(request.auth.uid)).data.role == 'customer'

// ✅ LIMITED ACCESS:
- Read/Update OWN user profile only
- Create orders (own orders)
- Read OWN orders only
- Create reviews (own reviews only)
- Add items to favorites
- Manage shopping cart
- Manage delivery addresses
```

---

## 🛡️ SECURITY RULES LOGIC

### **Dynamic Role Checking**
```javascript
// ✅ DYNAMIC - No hardcoded emails!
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

### **Collection Access Rules**
```javascript
// User Profiles - Dynamic based on role
match /userProfiles/{userId} {
  allow read, write: if isAdmin() || request.auth.uid == userId;
  allow create: if true; // Anyone can register
}

// Restaurants - Owner/Admin access
match /restaurants/{restaurantId} {
  allow read: if true; // Public read
  allow create: if isOwner() || isAdmin();
  allow update: if isRestaurantOwner(restaurantId) || isAdmin();
  allow delete: if isAdmin();
}

// Orders - Customer/Admin/Owner access
match /orders/{orderId} {
  allow read: if isAdmin() || 
               resource.data.userId == request.auth.uid ||
               isRestaurantOwner(resource.data.restaurantId);
  allow create: if isCustomer() || isAdmin();
  allow update: if isAdmin() || 
                 resource.data.userId == request.auth.uid;
  allow delete: if isAdmin();
}
```

---

## 🚀 HOW IT WORKS

### **1. User Registration**
1. User signs up → Firebase Auth creates account
2. System creates `userProfile` document with `role` field
3. Custom claims are set based on role
4. Security rules check claims for all operations

### **2. Admin Creation**
```dart
// Creates admin with custom claims
await AdminSetupHelper.createAdminUser();
// Sets: {role: 'admin', admin: true, permissions: [...]}
```

### **3. Permission Checking**
```javascript
// Security rules automatically check:
request.auth.token.role    // From custom claims
request.auth.token.admin    // Admin flag
request.auth.uid          // User ID for ownership
```

---

## 📊 PRIVILEGE MATRIX

| Collection | Admin | Owner | Customer |
|------------|---------|--------|----------|
| **userProfiles** | ✅ ALL | ✅ OWN | ✅ OWN |
| **restaurants** | ✅ ALL | ✅ OWN | ❌ READ ONLY |
| **menuItems** | ✅ ALL | ✅ OWN RESTAURANT | ❌ READ ONLY |
| **orders** | ✅ ALL | ✅ OWN RESTAURANT | ✅ OWN |
| **reviews** | ✅ ALL | ✅ OWN RESTAURANT | ✅ OWN |
| **cart** | ✅ ALL | ❌ | ✅ OWN |
| **favorites** | ✅ ALL | ❌ | ✅ OWN |
| **addresses** | ✅ ALL | ❌ | ✅ OWN |
| **qrCodeAnalytics** | ✅ ALL | ✅ OWN RESTAURANT | ✅ CREATE ONLY |
| **adminLogs** | ✅ ALL | ❌ | ❌ |
| **systemSettings** | ✅ ALL | ❌ | ❌ |

---

## 🎯 KEY BENEFITS

### ✅ **100% DYNAMIC**
- No hardcoded emails
- Role-based permissions
- Scalable user system
- Easy to add new roles

### ✅ **SECURE**
- Firebase Custom Claims
- Server-side validation
- Ownership verification
- Granular permissions

### ✅ **FLEXIBLE**
- Multiple admin levels
- Restaurant ownership
- Customer personalization
- Easy permission updates

---

## 🔧 ADMIN USER

**Current Admin:**
- **Email**: `ee@ee.com`
- **Password**: `Admin123!@#`
- **Role**: `admin`
- **Custom Claims**: `{role: 'admin', admin: true, permissions: [...]}`

**Any user with `role: 'admin'` in their profile gets admin privileges!**

---

## 🚀 DEPLOYMENT

1. **Deploy Security Rules** to Firebase Console
2. **Create Admin User** using app button
3. **Test All Roles** by creating different users
4. **Verify Permissions** work correctly

**Your system is now 100% dynamic and role-based!** 🎉
