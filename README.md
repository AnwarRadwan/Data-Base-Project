# 🚀 Sileen Boutique: Full-Stack Management & E-Commerce System
### [Project Overview]
A professional-grade management system designed to digitize boutique operations. This project demonstrates my ability to design complex relational databases, implement secure backend logic, and manage end-to-end user workflows in a full-stack environment.
---
## 🛠️ Technical Core & Skills Demonstrated
### 1. Database Engineering (MySQL)
*   **Complex Schema Design:** Developed a normalized database with 15+ tables handling complex relationships (One-to-Many, Many-to-Many).
*   **Data Integrity & ACID Compliance:** Implemented **Database Transactions** in the checkout process to ensure that sales records, stock deductions, and invoice generation either all succeed or all fail together.
*   **Advanced Querying:** Optimized performance using Joins, Aggregations (`GROUP BY`, `SUM`), and Subqueries for features like "Best Sellers" and "Order Analytics".
### 2. Backend Development (Python/Flask)
*   **State Management:** Implemented a robust session-based shopping cart system.
*   **Security & RBAC:** Developed a custom Authentication layer with **Role-Based Access Control** (Admin vs. Customer) to protect sensitive administrative routes.
*   **RESTful Principles:** Structured app routes logically for scalability and maintainability.
### 3. Business Logic Implementation
*   **Automated Inventory Lifecycle:** Created a system that automatically logs stock movements (IN/OUT) and updates inventory levels in real-time based on sales.
*   **Financial Processing:** Automated tax calculations (Decimal precision) and invoice generation during the checkout flow.
---
## 📋 Key Modules & Features
| Module | Technical Highlight |
| :--- | :--- |
| **Inventory System** | Multi-warehouse stock tracking with real-time updates. |
| **Transaction Engine** | Handles the entire lifecycle: Order -> Sale Item -> Stock Update -> Movement Log -> Invoice. |
| **Customer Portal** | Dynamic product filtering, search, and personal order history with invoice access. |
| **Admin Dashboard** | Centralized control for managing products, categories, and viewing system-wide sales. |
---
## 🚀 Installation & Setup
1.  **Clone the Repository:**
    ```bash
    git clone https://github.com/your-username/sileen-boutique.git
    ```
2.  **Database Migration:**
    *   Execute `Tables.sql` in MySQL to initialize the schema and seed data.
3.  **Environment Configuration:**
    *   Configure `db_config` in `app.py` with your local database credentials.
4.  **Launch:**
    ```bash
    pip install -r requirements.txt
    python app.py
    ```
---
## 📈 Future Enhancements (Critical Thinking)
*   [ ] **Security:** Implementing Bcrypt for password hashing (currently using a placeholder for demo purposes).
*   [ ] **Frontend:** Migrating to a modern framework like React for a more reactive UI.
*   [ ] **API:** Developing a REST API for potential mobile app integration.
---
