# Entity Relationship Diagram

The diagram below shows the main tables and their relationships.

```mermaid
erDiagram
    CUSTOMER ||--o{ CUSTOMER_ADDRESS : has
    CUSTOMER ||--o{ ORDERS : places
    CUSTOMER_ADDRESS ||--o{ ORDERS : used_for
    RESTAURANT ||--o{ MENU_ITEM : offers
    CUISINE_CATEGORY ||--o{ MENU_ITEM : groups
    RESTAURANT ||--o{ ORDERS : receives
    ORDERS ||--|{ ORDER_ITEM : contains
    MENU_ITEM ||--o{ ORDER_ITEM : selected_as
    ORDERS ||--o| PAYMENT : has
    ORDERS ||--o| DELIVERY : arranged_as
    DELIVERY_PARTNER o|--o{ DELIVERY : handles

    CUSTOMER {
        int customer_id PK
        varchar first_name
        varchar last_name
        varchar email UK
        varchar phone
    }
    CUSTOMER_ADDRESS {
        int address_id PK
        int customer_id FK
        varchar address_label
        varchar street_address
        varchar city
        varchar postal_code
        boolean is_default
    }
    RESTAURANT {
        int restaurant_id PK
        varchar restaurant_name
        varchar phone
        varchar street_address
        varchar city
        boolean is_open
    }
    CUISINE_CATEGORY {
        int category_id PK
        varchar category_name UK
    }
    MENU_ITEM {
        int menu_item_id PK
        int restaurant_id FK
        int category_id FK
        varchar item_name
        decimal price
        boolean is_available
    }
    ORDERS {
        int order_id PK
        int customer_id FK
        int restaurant_id FK
        int address_id FK
        datetime order_datetime
        varchar order_status
        decimal subtotal
        decimal total_amount
    }
    ORDER_ITEM {
        int order_item_id PK
        int order_id FK
        int menu_item_id FK
        int quantity
        decimal unit_price
    }
    PAYMENT {
        int payment_id PK
        int order_id FK
        varchar payment_method
        varchar payment_status
        decimal amount
    }
    DELIVERY_PARTNER {
        int partner_id PK
        varchar first_name
        varchar last_name
        varchar phone UK
        varchar vehicle_type
    }
    DELIVERY {
        int delivery_id PK
        int order_id FK
        int partner_id FK
        datetime assigned_at
        datetime delivered_at
        varchar delivery_status
    }
```
