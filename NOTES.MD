# BidNile — Database Design Notes

## 1. Schemas, Tables, and Their Purpose

The database was initially organized into four schemas to separate business responsibilities:

### Accounts
Stores user and financial account information.
- `City`: Stores cities and their country codes.
- `Members`: Stores member information and registration details.
- `Wallet`: Stores each member's balance and held amount.

### Operations
Manages warehouses and employees.
- `Warehouse`: Stores warehouse information, capacity, location, and manager.
- `Employees`: Stores employees and their assigned warehouses.

### Catalog
Manages the products listed for auction.
- `Categories`: Stores item categories and commission rates.
- `Items`: Stores items listed by members.
- `Photo`: Stores photos belonging to items.

### Auctions
Manages auction activities.
- `Auction`: Stores auction details, prices, dates, and statuses.
- `Bid`: Stores bids placed by members on auctions.

### Marketing
Added in Task 3.12 to separate marketing-related functionality.
- `Auctions_Follwers`: Stores the relationship between members and the auctions they follow.

This separation improves organization, maintainability, and security by grouping related tables together.

---

## 2. Relationships and Their Mapping

### One-to-One (1:1)
**Members and Wallet**

Each member has one wallet, and each wallet belongs to one member.

Mapped using `Wallet.MemberId` as both the Primary Key and Foreign Key referencing `Members.MemeberID`.

### One-to-Many (1:N)
Examples:
- `City` → `Members`: One city can have many members.
- `Categories` → `Items`: One category can contain many items.
- `Warehouse` → `Employees`: One warehouse can have multiple employees.
- `Auction` → `Bid`: One auction can have multiple bids.

Mapped using Foreign Keys on the many side.

### Many-to-Many (M:N)
**Members and Auctions**

A member can follow multiple auctions, and an auction can be followed by multiple members.

Mapped using the junction table `Marketing.Auctions_Follwers`, containing `MemberId` and `ActionID` as Foreign Keys.

A unique constraint on `(MemberId, ActionID)` prevents duplicate follow relationships.

### Recursive Relationship
Examples:
- `Members.InvitedByMemberId` references `Members.MemeberID`.
- `Categories.ParentCategoryCode` references `Categories.Code`.

These self-referencing Foreign Keys allow members to invite other members and categories to have parent categories.

### Circular Relationship
**Employees and Warehouse**

- `Employees.WarehouseId` references `Warehouse.WarehouseId`.
- `Warehouse.MangerId` references `Employees.MemberID`.

This creates a circular dependency between the two tables.

### Weak Entity
**Photo**

A photo depends on an item and cannot meaningfully exist without its parent item.

Mapped using `Photo.ItemID` as a Foreign Key referencing `Items.ItemId`, with `ON DELETE CASCADE` required so deleting an item also deletes its photos.

---

## 3. Data Types and Design Decisions

### Why UNIQUEIDENTIFIER for Members?
GUIDs provide globally unique identifiers and reduce the risk of ID collisions, especially when data comes from multiple systems.

### Why BIGINT for Bids?
An auction can receive a very large number of bids over time. `BIGINT` provides a much larger range than `INT`, making it suitable for a high-volume table.

### Why FLOAT for GPS but DECIMAL for Money?
- `FLOAT` is suitable for GPS coordinates because location values are approximate measurements.
- `DECIMAL` is used for money because it provides exact decimal precision and avoids floating-point rounding errors.

### Why DATETIMEOFFSET for Auctions?
Auctions may involve users and servers in different time zones. `DATETIMEOFFSET` stores the date and time together with its UTC offset, making time-zone handling more reliable.

---

## 4. Why Can't the Circular Relationship Be Created Inside CREATE TABLE?

Because each table depends on the other table existing first.

If the Foreign Key is created inside the first table, the referenced table may not exist yet.

The solution is:
1. Create both tables without the circular Foreign Keys.
2. Add the Foreign Keys afterward using `ALTER TABLE`.

This breaks the creation dependency while preserving referential integrity.

---

## 5. Data Insertion Order

The tables were populated in an order that respects Foreign Key dependencies.

The general order was:

1. `Accounts.City`
2. `Accounts.Members`
3. `Operations.Warehouse`
4. `Operations.Employees`
5. `Accounts.Wallet`
6. `Catalog.Categories`
7. `Catalog.Items`
8. `Catalog.Photo`
9. `Auctions.Auction`
10. `Auctions.Bid`
11. `Marketing.Auctions_Follwers`

The order matters because a referenced parent record must exist before inserting a child record.

For example:
- Cities must exist before members and warehouses.
- Members and warehouses must exist before employees.
- Categories, members, warehouses, and employees must exist before items.
- Items must exist before photos and auctions.
- Auctions and members must exist before bids and followed-auction records.

For the circular relationship, both Warehouse and Employees must exist before assigning the manager through the relevant Foreign Key.

---

## 6. Errors in Task 3.6 and Task 3.11

### Task 3.6 — Changing MaxItems to SMALLINT

**Error:** SQL Server prevented altering the `MaxItems` column because an existing CHECK constraint depended on it.

**Fix:**
1. Drop the dependent CHECK constraint.
2. Alter `MaxItems` to `SMALLINT`.
3. Re-create the CHECK constraint to ensure `MaxItems > 0`.

`SMALLINT` was selected because its maximum positive value is 32,767, which is sufficient for the required capacity of up to 30,000.

### Task 3.11 — Dropping IsVerified

**Error:** SQL Server refused to drop `IsVerified` because a DEFAULT constraint was attached to that column.

**Fix:**
1. Drop the DEFAULT constraint first.
2. Drop the `IsVerified` column.
3. Keep `VerifiedAt` as an optional column to store the verification timestamp.

SQL Server does not allow dropping a column while a dependent constraint still exists.

---

## 7. Task 5 — LeetCode 238: Product of Array Except Self

**Input:** `[1, 2, 3, 4]`

Prefix represents the product of all elements to the left.

Suffix represents the product of all elements to the right.

The result at each index is:

`Prefix × Suffix`

| Index | Number | Prefix | Suffix | Result |
|---:|---:|---:|---:|---:|
| 0 | 1 | 1 | 24 | 24 |
| 1 | 2 | 1 | 12 | 12 |
| 2 | 3 | 2 | 4 | 8 |
| 3 | 4 | 6 | 1 | 6 |

**Prefix Array:** `[1, 1, 2, 6]`

**Suffix Array:** `[24, 12, 4, 1]`

**Output:** `[24, 12, 8, 6]`

The algorithm calculates the product of all elements except the current element without using division.

- Time Complexity: `O(n)`
- Auxiliary Space: `O(1)` for the optimized solution, excluding the output array.

