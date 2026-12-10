
## 1. Schemas, Tables, and Why
Logical grouping improves security boundaries, permissions, maintainability, and naming clarity across bounded domains:
- **`Membership`:** `City`, `Member`, `Wallet` — manages user identity, locations, referrals, and balances.
- **`Logistics`:** `Warehouse`, `Employee` — handles physical storage facilities, capacity, and operational staff.
- **`Catalog`:** `Category`, `Item`, `ItemPhoto` — organizes hierarchical categories, item metadata/JSON specs, and photos.
- **`Bidding`:** `Auction`, `Bid`, `AuctionFollower` — runs auction lifecycles, high-frequency bids, and follower subscriptions.

## 2. Relationship Types in BidNile and Mapping
- **1:1:** `Member` and `Wallet` (each member has one wallet; mapped via `MemberId` as PK/FK with a `UNIQUE` constraint on `MemberId`).
- **1:N:** `City` → `Member`, `Category` → `Item`, `Item` → `Auction`, `Auction` → `Bid` — mapped via a `FOREIGN KEY` on the child table referencing the parent's `Id`.
- **M:N:** `Member` and `Auction` via `Marketing.AuctionFollower` — mapped using a junction table with a composite primary key `(MemberId, AuctionId)` plus `FollowedAt`.
- **Recursive (Self-Referencing):** `Member.InvitedById` → `Member.Id` and `Category.ParentCategoryId` → `Category.Id` — mapped with a nullable foreign key pointing to the same table's primary key.
- **Circular:** `Logistics.Warehouse.ManagerId` → `Logistics.Employee.Id` and `Logistics.Employee.WarehouseId` → `Logistics.Warehouse.Id` — two tables referencing each other across foreign keys.
- **Weak Entity:** `Catalog.ItemPhoto` depends on `Catalog.Item` for existence/identification — mapped with a foreign key referencing `Catalog.Item(Id)` so photos cannot exist without a parent item.

## 3. Data Type Choices
- **`GUID` (`UNIQUEIDENTIFIER`) for `Member.Id`:** Prevents sequential ID enumeration, supports distributed/client generation without collisions, and fits external public identifiers.
- **`BIGINT` for `Bid.Id`:** Bids are append-heavy and high-volume; `BIGINT` avoids overflow long after `INT` limits would be reached.
- **`FLOAT` for GPS (`Latitude`, `Longitude`):** Geographic coordinates are approximate floating-point measurements suited to spatial/coordinate calculations.
- **`DECIMAL` for money (`Balance`, `Mount`, `StartingPrice`, `BuyNowPrice`, `Commission`):** Exact base-10 fixed precision avoids floating-point rounding errors in financial values.
- **`DATETIMEOFFSET` for auctions (`StartsAt`, `EndsAt`):** Preserves exact UTC offset/time-zone context across regions so auction start and end times stay unambiguous.

## 4. Why Circular Relationships Can't Be Created Inside `CREATE TABLE`
A foreign key constraint requires the referenced table and column to already exist when the constraint is validated/created. When `Warehouse` references `Employee` and `Employee` references `Warehouse`, neither table exists yet in a single standalone `CREATE TABLE` statement—so one foreign key must be added afterward via `ALTER TABLE`, and rows must be inserted in stages (`INSERT` with `NULL`s, then `UPDATE`).

## 5. Table Population Order and Why
Parent/referenced rows must exist before dependent rows to satisfy `FOREIGN KEY` constraints:
1. `Membership.City`
2. `Membership.Member` (independent/root members first, then members with `InvitedById`)
3. `Membership.Wallet`
4. `Logistics.Warehouse` (inserted with `ManagerId = NULL` first)
5. `Logistics.Employee`
6. `UPDATE Logistics.Warehouse` to set `ManagerId`
7. `Catalog.Category` (parent categories before child categories)
8. `Catalog.Item`
9. `Catalog.ItemPhoto`
10. `Bidding.Auction`
11. `Bidding.Bid` and `Marketing.AuctionFollower`

## 6. Errors in 3.6 and 3.11 and How They Were Fixed
- **Errors encountered:** `PRIMARY KEY` duplicate key errors (`Msg 2627`) when running data scripts against a database already populated, and `FOREIGN KEY` violations (`Msg 547`, including `FK_Member_InvitedBy` and `FK_Warehouse_Employee_Manager`) when inserting child/dependent rows before referenced parent rows or circular references.
- **Fixes:** Tested on a clean database (`tett`) after applying schema/constraints, reordered `INSERT` statements by dependency, inserted members without referrers before members with `InvitedById`, and broke the `Warehouse`/`Employee` circular dependency by inserting warehouses with `NULL` `ManagerId` first and updating `ManagerId` after inserting employees.

## 7. Hand Trace from Task 5 — LeetCode 238: Product of Array Except Self

### Hand Trace for `nums = [1, 2, 3, 4]`

#### 1. Prefix Products (product of all elements to the left of index `i`)
- `prefix[0] = 1` *(no elements to the left)*
- `prefix[1] = prefix[0] * nums[0] = 1 * 1 = 1`
- `prefix[2] = prefix[1] * nums[1] = 1 * 2 = 2`
- `prefix[3] = prefix[2] * nums[2] = 2 * 3 = 6`

`prefix = [1, 1, 2, 6]`

---

#### 2. Suffix Products (product of all elements to the right of index `i`)
- `suffix[3] = 1` *(no elements to the right)*
- `suffix[2] = suffix[3] * nums[3] = 1 * 4 = 4`
- `suffix[1] = suffix[2] * nums[2] = 4 * 3 = 12`
- `suffix[0] = suffix[1] * nums[1] = 12 * 2 = 24`

`suffix = [24, 12, 4, 1]`

---

#### 3. Index-by-Index Summary & Final Result (`result[i] = prefix[i] * suffix[i]`)

| Index (`i`) | `nums[i]` | `prefix[i]` | `suffix[i]` | `result[i] = prefix[i] * suffix[i]` |
| :---: | :---: | :---: | :---: | :---: |
| **0** | 1 | 1 | 24 | **24** |
| **1** | 2 | 1 | 12 | **12** |
| **2** | 3 | 2 | 4 | **8** |
| **3** | 4 | 6 | 1 | **6** |

**Final Output:** `[24, 12, 8, 6]`