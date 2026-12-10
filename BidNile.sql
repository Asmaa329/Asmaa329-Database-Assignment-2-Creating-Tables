
CREATE DATABASE BidNile;
GO
USE BidNile;
GO
/* ---------------------------------------------------------------------
   TASK 2 - Tables (no FOREIGN KEY here; FK columns exist, FKs in 3.1)
   --------------------------------------------------------------------- */
GO
CREATE SCHEMA Membership;   
GO
CREATE SCHEMA Logistics;    
GO
CREATE SCHEMA Catalog;      
GO
CREATE SCHEMA Bidding;      
GO

CREATE TABLE Membership.City
(
    Id INT IDENTITY(1,1) NOT NULL
      CONSTRAINT PK_City PRIMARY KEY ,
   
    CityName NVARCHAR(60) NOT NULL,
   
    CountryCode CHAR(2) NOT NULL
       CONSTRAINT CK_City_CountryCode CHECK (CountryCode IN ('EG','SA','AE'))
       CONSTRAINT UQ_City_Name_CountryCode UNIQUE (CityName, CountryCode),
   
);
GO
CREATE TABLE Membership.Member
(
    Id UNIQUEIDENTIFIER NOT NULL
        CONSTRAINT DF_Member_MemberId DEFAULT NEWID()
        CONSTRAINT PK_Member PRIMARY KEY,

    FullName NVARCHAR(100) NOT NULL,
   
    Email VARCHAR(254) NOT NULL
        CONSTRAINT UQ_Member_Email UNIQUE ,
       
    Phone VARCHAR(16) NOT NULL,

    NationalID VARCHAR(20) NOT NULL
         CONSTRAINT UQ_Member_NationalID UNIQUE ,
   
    BirthDate DATE NOT NULL
         CONSTRAINT CK_Member_BirthDate CHECK (BirthDate <= DATEADD(YEAR, -18, CAST(SYSDATETIME() AS DATE))),

    IsVerified BIT NOT NULL
         CONSTRAINT DF_Member_IsVerified DEFAULT 0,

    RegisteredAt DATETIME2(3) NOT NULL
         CONSTRAINT DF_Member_RegisteredAt DEFAULT SYSUTCDATETIME(),

    CityId INT NOT NULL,     
    
    InvitedById  UNIQUEIDENTIFIER NULL, 

    
);
GO
CREATE TABLE Membership.Wallet
(
    MemberId   UNIQUEIDENTIFIER NOT NULL,
   
    Balance DECIMAL(12,2) NOT NULL
         CONSTRAINT DF_Wallet_Balance DEFAULT 0
         CONSTRAINT CK_Wallet_Balance CHECK (Balance >= 0 ),
   
   Mount DECIMAL(12,2) NOT NULL
         CONSTRAINT DF_Wallet_Mount DEFAULT 0,
         
   
    Currency CHAR(3) NOT NULL
         CONSTRAINT DF_Wallet_Currency DEFAULT 'EGP',
     
     LastUpdate DATETIME2(3) NOT NULL
         CONSTRAINT DF_Wallet_LastUpdate DEFAULT SYSUTCDATETIME(),

   CONSTRAINT CK_Wallet_Mount CHECK (Balance >= Mount AND Mount >= 0 ),
);
GO
CREATE TABLE Logistics.Warehouse
(
      Id  INT IDENTITY(1,1) NOT NULL,
           CONSTRAINT PK_Warehouse PRIMARY KEY (Id),

      Name NVARCHAR(80) NOT NULL
          CONSTRAINT UQ_Warehouse_Name UNIQUE,

      Capacity INT NOT NULL
           CONSTRAINT CK_Warehouse_Capacity CHECK (Capacity > 0 ),

      Latitude FLOAT NOT NULL
           CONSTRAINT CK_Warehouse_Latitude  CHECK (Latitude  BETWEEN -90  AND 90),

      Longitude FLOAT NOT NULL
           CONSTRAINT CK_Warehouse_Longitude  CHECK (Longitude  BETWEEN -180  AND 180),

      CityId INT NOT NULL,

      ManagerId  UNIQUEIDENTIFIER  NULL,

      ManagerSince DATE              NULL,

       CONSTRAINT CK_Warehouse_ManagerPair
        CHECK ((ManagerId IS NULL AND ManagerSince IS NULL)
            OR (ManagerId IS NOT NULL AND ManagerSince IS NOT NULL))
);

GO
CREATE TABLE Logistics.Employee
(
    Id UNIQUEIDENTIFIER NOT NULL
           CONSTRAINT PK_Employee PRIMARY KEY ,

    WarehouseId INT  NOT NULL, 

);
GO
CREATE TABLE Catalog.Category
(
    Id INT NOT NULL
           CONSTRAINT PK_Category PRIMARY KEY ,
    
    NameEn VARCHAR(50) NOT NULL
            CONSTRAINT UQ_Category_NameEn UNIQUE,

    NameAr NVARCHAR(50) NULL,

     Commission DECIMAL(4,2) NOT NULL
           CONSTRAINT CK_Category_Commission CHECK (Commission BETWEEN 0 AND 30),

     ParentCategoryId INT NULL, 

 );     
GO

 CREATE TABLE Catalog.Item
 (
    Id INT IDENTITY(1,1) NOT NULL
          CONSTRAINT PK_Item PRIMARY KEY ,

    Title NVARCHAR(150) NOT NULL,

    Description NVARCHAR(MAX) NULL,

    Score TINYINT NOT NULL
           CONSTRAINT CK_Item_Score CHECK (Score BETWEEN 1 AND 10),

    Specifications NVARCHAR(MAX) NOT NULL
           CONSTRAINT CK_Item_Specifications CHECK (ISJSON(Specifications) = 1),

     ListedAt DATETIME2(3) NOT NULL
           CONSTRAINT DF_Item_ListedAt DEFAULT SYSUTCDATETIME(),

     SellerId  UNIQUEIDENTIFIER  NOT NULL,  
     
     InspectorId  UNIQUEIDENTIFIER  NULL,        
     
     CategoryId  INT NOT NULL,  
     
     WarehouseId  INT NULL,       
     
     CONSTRAINT CK_Item_SellerNotInspector CHECK (SellerId <> InspectorId),
 );

GO
 CREATE TABLE Catalog.ItemPhoto
(
    Id INT NOT NULL, 
          CONSTRAINT PK_ItemPhoto PRIMARY KEY (Id, Position),

    Position TINYINT NOT NULL
           CONSTRAINT CK_ItemPhoto_Position CHECK (Position BETWEEN 1 AND 20),

    Url VARCHAR(500) NOT NULL,

    IsMain  BIT  NOT NULL
             CONSTRAINT DF_ItemPhoto_IsMain DEFAULT 0,
);

GO
CREATE TABLE Bidding.Auction
(
    Id   INT IDENTITY(1,1) NOT NULL
               CONSTRAINT PK_Auction PRIMARY KEY ,

    ItemId INT NOT NULL,   
    
    StartingPrice DECIMAL(12,2)     NOT NULL
                CONSTRAINT CK_Auction_StartingPrice CHECK (StartingPrice > 0),

    ReservePrice  DECIMAL(12,2)     NULL,

    BidIncrement  DECIMAL(12,2)     NOT NULL
                  CONSTRAINT DF_Auction_BidIncrement DEFAULT 50.00
                  CONSTRAINT CK_Auction_BidIncrement  CHECK (BidIncrement > 0),

    StartsAt      DATETIMEOFFSET    NOT NULL,

    EndsAt        DATETIMEOFFSET    NOT NULL,

    Status        VARCHAR(20)       NOT NULL
                  CONSTRAINT DF_Auction_Status DEFAULT 'Draft'
                  CONSTRAINT CK_Auction_Status CHECK (Status IN ('Draft','Live','Ended','Cancelled')),

     CONSTRAINT CK_Auction_ReservePrice
        CHECK (ReservePrice IS NULL OR ReservePrice >= StartingPrice),
     
     CONSTRAINT CK_Auction_EndAfterStart CHECK (EndsAt > StartsAt),
);
GO
CREATE TABLE Bidding.Bid
(
    Id     BIGINT IDENTITY(1,1) NOT NULL
              CONSTRAINT PK_Bid PRIMARY KEY,

    AuctionId INT                  NOT NULL,   
                
    MemberId  UNIQUEIDENTIFIER     NOT NULL,    
    
    Amount    DECIMAL(12,2)        NOT NULL
              CONSTRAINT CK_Bid_Amount CHECK (Amount > 0),

    PlacedAt  DATETIME2(3)         NOT NULL
              CONSTRAINT DF_Bid_PlacedAt DEFAULT SYSUTCDATETIME(),

    IpAddress VARCHAR(45)          NOT NULL,                
    
    CONSTRAINT UQ_Bid_AuctionId_Amount UNIQUE (AuctionId, Amount)
);
GO

CREATE TABLE Bidding.AuctionFollower
(
    MemberId   UNIQUEIDENTIFIER NOT NULL, 
    
    AuctionId  INT              NOT NULL, 
    
    FollowedAt DATETIME2(3)     NOT NULL
               CONSTRAINT DF_AuctionFollower_FollowedAt DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_AuctionFollower PRIMARY KEY (MemberId, AuctionId)
);
GO

/* =====================================================================
   TASK 3 - ALTER (tables already contain rows: never drop & re-create)
   ===================================================================== */


-- 3.1
ALTER TABLE Membership.Member
ADD CONSTRAINT FK_Member_City
    FOREIGN KEY (CityId) REFERENCES Membership.City (Id);
-- 3.1
ALTER TABLE Membership.Member
ADD CONSTRAINT FK_Member_InvitedBy
    FOREIGN KEY (InvitedById) REFERENCES Membership.Member (Id);
-- 3.1
ALTER TABLE Membership.Wallet ADD CONSTRAINT FK_Wallet_Member
    FOREIGN KEY (MemberId) REFERENCES Membership.Member (Id);
-- 3.1
ALTER TABLE Logistics.Warehouse ADD CONSTRAINT FK_Warehouse_City
    FOREIGN KEY (CityId) REFERENCES Membership.City (Id);
-- 3.1 
ALTER TABLE Logistics.Warehouse ADD CONSTRAINT FK_Warehouse_Employee_Manager
    FOREIGN KEY (ManagerId) REFERENCES Logistics.Employee (Id);
-- 3.1
ALTER TABLE Logistics.Employee ADD CONSTRAINT FK_Employee_Member
    FOREIGN KEY (Id) REFERENCES Membership.Member (Id);
-- 3.1
ALTER TABLE Logistics.Employee ADD CONSTRAINT FK_Employee_Warehouse
    FOREIGN KEY (WarehouseId) REFERENCES Logistics.Warehouse (Id);
-- 3.1
ALTER TABLE Catalog.Category ADD CONSTRAINT FK_Category_Category_Parent
    FOREIGN KEY (ParentCategoryId) REFERENCES Catalog.Category (Id);
-- 3.1
ALTER TABLE Catalog.Item ADD CONSTRAINT FK_Item_Member_Seller
    FOREIGN KEY (SellerId) REFERENCES Membership.Member (Id);
-- 3.1
ALTER TABLE Catalog.Item ADD CONSTRAINT FK_Item_Member_Inspector
    FOREIGN KEY (InspectorId) REFERENCES Membership.Member (Id);
-- 3.1
ALTER TABLE Catalog.Item ADD CONSTRAINT FK_Item_Category
    FOREIGN KEY (CategoryId) REFERENCES Catalog.Category (Id);
-- 3.1
ALTER TABLE Catalog.Item ADD CONSTRAINT FK_Item_Warehouse
    FOREIGN KEY (WarehouseId) REFERENCES Logistics.Warehouse (Id);
-- 3.1 
ALTER TABLE Catalog.ItemPhoto ADD CONSTRAINT FK_ItemPhoto_Item
    FOREIGN KEY (Id) REFERENCES Catalog.Item (Id) ON DELETE CASCADE;
-- 3.1
ALTER TABLE Bidding.Auction ADD CONSTRAINT FK_Auction_Item
    FOREIGN KEY (ItemId) REFERENCES Catalog.Item (Id);
-- 3.1
ALTER TABLE Bidding.Bid ADD CONSTRAINT FK_Bid_Auction
    FOREIGN KEY (AuctionId) REFERENCES Bidding.Auction (Id);
-- 3.1
ALTER TABLE Bidding.Bid ADD CONSTRAINT FK_Bid_Member
    FOREIGN KEY (MemberId) REFERENCES Membership.Member (Id);
-- 3.1
ALTER TABLE Bidding.AuctionFollower ADD CONSTRAINT FK_AuctionFollower_Member
    FOREIGN KEY (MemberId) REFERENCES Membership.Member (Id);
-- 3.1
ALTER TABLE Bidding.AuctionFollower ADD CONSTRAINT FK_AuctionFollower_Auction
    FOREIGN KEY (AuctionId) REFERENCES Bidding.Auction (Id);
GO


-- 3.2 
ALTER TABLE Membership.Member
    ADD AppLanguage CHAR(2) NOT NULL
        CONSTRAINT DF_Member_AppLanguage DEFAULT 'ar'
        CONSTRAINT CK_Member_AppLanguage CHECK (AppLanguage IN ('ar','en'));
GO

-- 3.3 
ALTER TABLE Catalog.Item
    ADD IsFeatured BIT NOT NULL
        CONSTRAINT DF_Item_IsFeatured DEFAULT 0;
GO

-- 3.4 
EXEC sp_rename 'Bidding.Bid.IpAddress','DeviceIp','COLUMN';
GO
ALTER TABLE Logistics.Warehouse
DROP CONSTRAINT CK_Warehouse_Capacity;
GO
EXEC sp_rename 'Logistics.Warehouse.Capacity','MaxItems','COLUMN';
GO
ALTER TABLE Logistics.Warehouse
ADD CONSTRAINT CK_Warehouse_MaxItems CHECK (MaxItems > 0 ) ;

GO

-- 3.5 
ALTER TABLE Membership.Member
    ALTER COLUMN FullName NVARCHAR(150) NOT NULL;
GO
-- 3.6 
ALTER TABLE Logistics.Warehouse
DROP CONSTRAINT CK_Warehouse_MaxItems;
GO
ALTER TABLE Logistics.Warehouse
    ALTER COLUMN MaxItems SMALLINT NOT NULL;
GO
ALTER TABLE Logistics.Warehouse
ADD CONSTRAINT CK_Warehouse_MaxItems CHECK (MaxItems > 0 AND MaxItems <= 30000 ) ;

-- 3.7 
GO
ALTER TABLE Catalog.Category DROP CONSTRAINT CK_Category_Commission;
GO
ALTER TABLE Catalog.Category ADD CONSTRAINT CK_Category_Commission
   CHECK (Commission BETWEEN 0 AND 25);
GO
-- 3.8 New status PendingReview + new default.
ALTER TABLE Bidding.Auction DROP  CONSTRAINT DF_Auction_Status; 
GO
ALTER TABLE Bidding.Auction DROP  CONSTRAINT CK_Auction_Status ;
GO
ALTER TABLE Bidding.Auction ADD CONSTRAINT CK_Auction_Status CHECK (Status IN ( 'PendingReview','Draft','Live','Ended','Cancelled'));
GO
ALTER TABLE Bidding.Auction ADD CONSTRAINT DF_Auction_Status DEFAULT 'PendingReview' FOR Status;
GO

-- 3.9 Buy Now price (optional). Column first
ALTER TABLE Bidding.Auction ADD BuyNowPrice DECIMAL(12,2) NULL;
GO
-- WITH CHECK: every existing row has BuyNowPrice = NULL, so validating is
-- instant and always passes. It also makes the constraint "trusted" so the
-- optimizer can use it. WITH NOCHECK would skip old rows and leave it untrusted.
ALTER TABLE Bidding.Auction WITH CHECK ADD CONSTRAINT CK_Auction_BuyNowPrice
    CHECK (BuyNowPrice IS NULL OR BuyNowPrice > StartingPrice);
GO

-- 3.10 Mobile must be unique 
ALTER TABLE Membership.Member ADD CONSTRAINT UQ_Member_Phone UNIQUE (Phone);
GO

-- 3.11 VerifiedAt replaces IsVerified.
ALTER TABLE Membership.Member ADD VerifiedAt DATETIME2(3) NULL;
GO
ALTER TABLE Membership.Member DROP CONSTRAINT DF_Member_IsVerified;
GO
ALTER TABLE Membership.Member DROP COLUMN IsVerified;
GO

-- 3.12 
CREATE SCHEMA Marketing;
GO
ALTER SCHEMA Marketing TRANSFER Bidding.AuctionFollower;
GO
