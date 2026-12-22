# OneStop Mart — Online General Store (Java Spring Boot Capstone Project)

**OneStop Mart** is a full-stack online general store built with a layered **Java Spring Boot REST API**, **Spring Data JPA / Hibernate**, a persistent **H2 file database** (easily switchable to MySQL/PostgreSQL via environment variables), and a responsive **Dark-by-Default / Light-Mode** web storefront.

---

## Features Overview

- **Brand & Responsive Storefront**
  - Custom SVG brand logo displayed on the opening/loading splash screen, sticky header, footer, and order receipts.
  - Dark theme by default with a persistent Light/Dark toggle.
  - Responsive layout across desktop, tablet, and mobile viewports.
- **6 Categories & 30 Seeded Products**
  - **Daily Needs**: Basmati rice, cooking oil, herbal bath soap, keratin shampoo, organic toor dal
  - **Beauty**: Ceramide day cream, matte lipstick, Vitamin C face wash, Eau de Parfum, matte sunscreen
  - **Fashion**: Cotton polo, running shoes, chronograph watch, denim jacket, canvas sneakers
  - **Electronics**: ANC wireless earphones, 65W GaN charger, MagArmor phone case, AMOLED smartwatch, USB-C cable
  - **Food**: Peri-peri makhana, California almonds & cashews, raw forest honey, kettle chips, dark chocolate trail mix
  - **Stationery**: Dotted hardcover notebook, gel pen set, commuter laptop backpack, fountain pen, desk organizer kit
- **Search, Voice Search & Filtering**
  - Keyword search across product name, brand, description, and category.
  - Web Speech API voice search with an interactive **text-search fallback modal** when voice input is unavailable or denied.
  - Filters by category, brand, min/max price, minimum rating, and sorting (featured, price asc/desc, rating, name).
- **Persistent Cart, First-3-Orders Discount & Checkout**
  - Database-persisted shopping cart keyed by `X-Cart-Token`.
  - **First-Three-Orders Discount** enforced in the backend via `DiscountPolicyService`.
  - Checkout collects customer name, phone number, age, optional email, and delivery address/location.
  - Payment options: **Cash on Delivery (COD)** and **GPay (Simulated Demo Flow)**.
  - Order cancellation supported while the order is in `ORDER_PLACED`, `PACKED`, or `SEALED` state (automatically restores stock and frees the discount slot).
- **5-Stage Order Tracking & Thank-You Notifications**
  - Live progress tracker: **Order Placed → Packed → Sealed → Dispatched → Delivered**.
  - Displays order date, each status update timestamp, **expected delivery date**, and **actual delivery date** once delivered.
  - **Two Thank-You Notifications** (simulated SMS/Email, logged on the server and viewable in the in-app Notifications drawer): one when the order is placed and a second upon delivery.

---

## Setup & Run Instructions

### Prerequisites
- **Java 21+** (tested with OpenJDK 25.0.4.1 LTS)
- **Maven 3.6.3+**

### Running Locally (Default Persistent H2 Database)

From the project root (`onestop-mart`):

```bash
mvn spring-boot:run
```

Or on Windows PowerShell using the local JDK/Maven installation if not on `PATH`:

```powershell
$env:JAVA_HOME = "C:\Users\dhana\.vscode\extensions\redhat.java-1.58.0-win32-x64\jre\25.0.4.1-win32-x86_64"
& "C:\Users\dhana\.m2\wrapper\dists\apache-maven-3.6.3-bin\1iopthnavndlasol9gbrbg6bf2\apache-maven-3.6.3\bin\mvn.cmd" spring-boot:run
```

Then open:
- **Storefront UI**: `http://localhost:8080`
- **H2 Database Console**: `http://localhost:8080/h2-console` (JDBC URL: `jdbc:h2:file:./data/onestopmart`, User: `sa`, Password: empty)

### Running Automated Tests

```bash
mvn test
```

### Switching to MySQL / External DB or Notification Webhook

Keep credentials in environment variables rather than source files:

```bash
export SPRING_DATASOURCE_URL="jdbc:mysql://localhost:3306/onestopmart"
export SPRING_DATASOURCE_DRIVER="com.mysql.cj.jdbc.Driver"
export SPRING_DATASOURCE_USERNAME="your_user"
export SPRING_DATASOURCE_PASSWORD="your_password"

# Optional external notification webhook
export ONESTOPMART_NOTIFICATION_MODE="WEBHOOK"
export ONESTOPMART_NOTIFICATION_WEBHOOK_URL="https://your-provider.example/send"
export ONESTOPMART_NOTIFICATION_API_KEY="your_secret_key"
```

---

## Architecture Overview

```text
src/main/java/com/onestopmart/
├── config/          # DataSeeder, DiscountPolicyProperties, NotificationProperties
├── controller/      # REST Controllers (@RestController) for Categories, Products, Cart, Orders, Customers, Notifications
├── dto/             # Validated request & immutable response Java records
├── exception/       # GlobalExceptionHandler (@RestControllerAdvice) & ApiError
├── model/           # JPA Entities & Domain Enums (OrderStatus, PaymentMethod, PaymentStatus, etc.)
├── repository/      # Spring Data JPA Repositories + JpaSpecificationExecutor
└── service/         # Business logic (DiscountPolicyService, OrderService, CartService, ProductService, NotificationService, etc.)
```

---

## Database Design

```mermaid
erDiagram
    CATEGORIES ||--o{ PRODUCTS : contains
    PRODUCTS ||--o{ REVIEWS : receives
    CARTS ||--o{ CART_ITEMS : holds
    PRODUCTS ||--o{ CART_ITEMS : referenced_in
    CUSTOMERS ||--o{ ORDERS : places
    ORDERS ||--o{ ORDER_ITEMS : contains
    ORDERS ||--|| PAYMENTS : has
    ORDERS ||--o{ ORDER_STATUS_HISTORY : tracks
    ORDERS ||--o{ NOTIFICATIONS : triggers
```

Core tables: `categories`, `products`, `reviews`, `customers`, `carts`, `cart_items`, `orders`, `order_items`, `payments`, `order_status_history`, `notifications`.

---

## First-Three-Orders Discount Rules

Defined in a single authoritative place:
- Configuration: `onestopmart.discount.*` in `src/main/resources/application.properties` bound to `DiscountPolicyProperties`
- Enforcement: `DiscountPolicyService` (invoked by `CustomerController` for previews and enforced server-side inside `OrderService.placeOrder`)

| Non-Cancelled Order # | Discount Applied | Max Cap |
|---|---|---|
| 1st Order | **15%** | ₹750.00 |
| 2nd Order | **10%** | ₹750.00 |
| 3rd Order | **5%** | ₹750.00 |
| 4th+ Order | **0%** | — |

- Customers are tracked consistently by normalized phone number (`PhoneNormalizer`).
- Cancelled orders do **not** consume a discount slot; cancelling an eligible order preserves the customer's remaining discount quota.

---

## Order Workflow

```text
ORDER_PLACED ──▶ PACKED ──▶ SEALED ──▶ DISPATCHED ──▶ DELIVERED
      │            │          │
      └────────────┴──────────┴──▶ CANCELLED (Allowed only before DISPATCHED; restores stock)
```

- **Expected Delivery Date**: Computed as `orderDate + 3 days`.
- **Actual Delivery Date**: Recorded automatically when the order transitions to `DELIVERED`, along with the **2nd Thank-You Notification**.

---

## Simulated Features & Incomplete / Production Notes

Clearly labelled simulated features included for capstone demonstration:
1. **GPay (Simulated Demo Flow)**: `PaymentMethod.GPAY_DEMO` simulates a UPI authorization step and assigns a `GPAY-DEMO-*` reference (`PaymentStatus.SIMULATED_PAID`). **No real payment gateway, bank API, or money transfer occurs.**
2. **SMS & Email Thank-You Notifications**: `NotificationService` defaults to `SIMULATED` mode — messages are logged cleanly on the server and persisted in the `notifications` table for viewing in the UI. Real provider integration requires configuring `ONESTOPMART_NOTIFICATION_MODE=WEBHOOK` and provider credentials via environment variables.
3. **Capstone Demo Courier Controls**: The Tracking page includes an **Advance to Next Stage** button (`POST /api/orders/{orderCode}/advance-status`) so evaluators can simulate warehouse packing, sealing, dispatch, and final delivery without an external courier webhook.
4. **Not Included (Out of Capstone Scope)**: User password/JWT login authentication, live payment gateway webhooks (Razorpay/Stripe), and live carrier tracking webhooks.

---

## REST API Reference & Example Postman Requests

Import [`postman/OneStopMart.postman_collection.json`](postman/OneStopMart.postman_collection.json) directly into Postman, or use the requests below against `http://localhost:8080`.

### 1. Product Search & Filtering
```http
GET /api/products?q=rice&sort=price_asc
GET /api/products?brand=SonicWave&minRating=4
```

### 2. Category Browsing
```http
GET /api/categories
GET /api/products?category=beauty
GET /api/products?categoryId=1
```

### 3. Cart & Checkout
```http
# Add item to cart
POST /api/cart/items
X-Cart-Token: demo-cart-001
Content-Type: application/json

{
  "productId": 1,
  "quantity": 2
}

# Preview First-3-Orders discount
GET /api/customers/discount-preview?phone=9876543210&subtotal=1098.00

# Place order (Cash on Delivery or GPay Demo)
POST /api/orders
Content-Type: application/json

{
  "cartToken": "demo-cart-001",
  "customerName": "Aarav Sharma",
  "customerPhone": "9876543210",
  "customerAge": 23,
  "customerEmail": "aarav@example.com",
  "deliveryAddress": "42 MG Road, Indiranagar, Bengaluru 560038",
  "paymentMethod": "GPAY_DEMO",
  "simulatedGpayUpiId": "aarav.demo@okicici",
  "simulatedGpayConfirmed": true
}
```

### 4. Order Cancellation
```http
POST /api/orders/OSM-20261216-XXXXX/cancel
Content-Type: application/json

{
  "reason": "Updated delivery address"
}
```

### 5. Order Tracking & Demo Stage Progression
```http
GET /api/orders/OSM-20261216-XXXXX
POST /api/orders/OSM-20261216-XXXXX/advance-status
GET /api/notifications?orderCode=OSM-20261216-XXXXX
```

### 6. Product Details & Customer Reviews
```http
GET /api/products/1

POST /api/products/1/reviews
Content-Type: application/json

{
  "reviewerName": "Meera Nair",
  "rating": 5,
  "title": "Excellent quality",
  "comment": "Fresh packaging and quick delivery!"
}
```
