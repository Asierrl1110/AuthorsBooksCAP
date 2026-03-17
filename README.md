# SAP CAP Bookshop Example – Learning Project

## Overview

This project is a **SAP CAP (Cloud Application Programming Model)** example application that manages a **bookshop catalog**.
It demonstrates key CAP concepts including:

* Domain modeling with CDS
* OData services
* Business logic in JavaScript
* Custom actions
* Security and authorization
* Service projections

The application exposes two services:

* **AdminService** → for administrators managing authors and books
* **CatalogService** → for customers browsing the catalog and ordering books

---

# Project Structure

The project follows the **standard CAP structure**.

| Folder / File  | Purpose                                                     |
| -------------- | ----------------------------------------------------------- |
| `app/`         | UI applications (currently empty in this project)           |
| `db/`          | Domain data model and persistence definitions               |
| `srv/`         | Service definitions, business logic and authorization rules |
| `package.json` | Project configuration and dependencies                      |
| `README.md`    | Project documentation                                       |

---

# Domain Model (`db/`)

The domain model defines the **core business entities** of the application.

### Entities

**Books**

* Title (localized)
* Author (association)
* Genre
* Publication country
* Stock
* Price
* Hardcover indicator

**Authors**

* Name
* Date of birth / death
* Epoch
* Associated books

**Epochs**

* Code list representing historical periods.

The model also uses CAP reusable aspects such as:

* `cuid` → automatically generated UUID keys
* `managed` → audit fields (`createdAt`, `modifiedAt`, etc.)

---

# Services (`srv/`)

## AdminService

**Path**

```
/odata/v4/admin
```

Purpose:
Administrative operations for managing the data.

Exposes:

* Books
* Authors

Capabilities:

* Create books
* Update books
* Delete books (only when stock = 0)
* Manage authors

Business validation implemented in:

```
srv/admin-service.js
```

Example rule:

* Author's **date of death cannot be before date of birth**.

---

## CatalogService

**Path**

```
/odata/v4/cat
```

Purpose:
Public catalog for customers.

Exposes:

* Books (read-only)
* Authors (read-only)

Additional features:

* Displays **discount label for overstocked books**
* Allows customers to **submit orders**

Custom action:

```
submitOrder(book, quantity)
```

This action:

1. Validates the requested quantity
2. Checks book availability
3. Reduces stock
4. Returns updated stock

Business logic implemented in:

```
srv/cat-service.js
```

---

# Security and Authorization

Security rules are defined using **CDS annotations**.

## AdminService Security

File:

```
srv/admin-service-auth.cds
```

Rules:

* Only users with role **admin** can access Authors
* Admins can:

  * READ
  * CREATE
  * UPDATE Books
* Books can only be **deleted if stock = 0**

---

## CatalogService Security

File:

```
srv/cat-service-auth.cds
```

Rules:

* Books and Authors are **read-only**
* The `submitOrder` action requires an **authenticated user**

---

# Running the Application

1. Install dependencies

```
npm install
```

2. Start the CAP development server

```
cds watch
```

3. Open the service endpoints:

Admin Service:

```
http://localhost:4004/odata/v4/admin
```

Catalog Service:

```
http://localhost:4004/odata/v4/cat
```

---

# Example API Requests

## Get Books

```
GET /odata/v4/cat/Books
```

---

## Submit Order

```
POST /odata/v4/cat/submitOrder
```

Example request body:

```
{
 "book": "BOOK_ID",
 "quantity": 3
}
```

Response:

```
{
 "stock": 97
}
```

---

# CAP Concepts Demonstrated

This project demonstrates several important CAP features:

* CDS data modeling
* Service projections
* Custom actions
* Lifecycle hooks (`before`, `after`, `on`)
* Authorization annotations
* Query API (`SELECT`, `UPDATE`)
* Service-based architecture

---

# Learn More

Official SAP CAP documentation:

https://cap.cloud.sap/docs