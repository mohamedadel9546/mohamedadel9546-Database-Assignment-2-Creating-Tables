
CREATE TABLE Accounts.City
(
    CityId INT IDENTITY(1,1) NOT NULL,

    Name NVARCHAR(60) NOT NULL,

    CountryCode CHAR(2) NOT NULL,

    CONSTRAINT PK_City
        PRIMARY KEY (CityId),

    CONSTRAINT UQ_City_Name_CountryCode
        UNIQUE (Name, CountryCode)
);
GO



create table Accounts.Members
(
  MemeberID uniqueidentifier not null
   CONSTRAINT DF_Member_MemberId DEFAULT NEWID(),

  FullName nvarchar(100) not null,

  Email nvarchar(254) not null
   CONSTRAINT UQ_Member_Email unique(Email),

  Mobile nvarchar(16) not null,

  nationalID nvarchar(20) not null
      CONSTRAINT UQ_Member_nationalID unique(nationalID) ,

  RegisteredAt datetime2(3) not null
   CONSTRAINT DF_Member_RegisteredAt default SYSUTCDATETIME(),

  IsVerified bit not null
    CONSTRAINT DF_Member_IsVerified default 0,

  BirthDate date not null,

  CityId int  not null,

  InvitedByMemberId UNIQUEIDENTIFIER NULL 
)
go


CREATE TABLE Accounts.Wallet
(
    MemberId UNIQUEIDENTIFIER NOT NULL,

    Balance DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_Wallet_Balance DEFAULT 0,

    HeldAmount DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_Wallet_HeldAmount DEFAULT 0,

    Currency CHAR(3) NOT NULL
        CONSTRAINT DF_Wallet_Currency DEFAULT 'EGP',

    LastUpdatedAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_Wallet_LastUpdatedAt DEFAULT SYSUTCDATETIME(),

    CONSTRAINT PK_Wallet
        PRIMARY KEY (MemberId),

    CONSTRAINT CK_Wallet_Balance
        CHECK (Balance >= 0),

    CONSTRAINT CK_Wallet_HeldAmount
        CHECK (HeldAmount >= 0 AND HeldAmount <= Balance)
);
GO


 CREATE TABLE Operations.Employees
 (
  MemberID uniqueidentifier not null,

  WarehouseId int not null

  constraint PK_MemberID
    primary key (MemberID)

 )
 go
 GO

 
 CREATE TABLE Operations.Warehouse
 (
 WarehouseId int identity 
  constraint PK_WarehouseId primary key(WarehouseId),

  Name nvarchar(80) not null
   constraint UQ_Name unique(Name),

   Capacity int not null
    constraint CK_Capacity check(Capacity>0),

    cityId int not null,

    Latitude FLOAT NOT NULL
     CONSTRAINT CK_Warehouse_Latitude
        CHECK (Latitude BETWEEN -90 AND 90),

    Longitude FLOAT NOT NULL
      CONSTRAINT CK_Warehouse_Longitude
         CHECK (Longitude BETWEEN -180 AND 180),

    
    MangerId uniqueidentifier not null
      CONSTRAINT UQ_MangerId unique(MangerId),

    MangmentStartAT DATE NOT NULl
      
 )
 
 GO


 CREATE TABLE Catalog.Categories
 (
    Code int not null
      constraint PK_Categories primary key(Code),
     
    NameEn nvarchar(50) not null
      constraint UQ_NameEn unique(NameEn),

    NameAr nvarchar(50) null
         constraint UQ_NameAr unique(NameAr),
   
   CommissionRate decimal(5,2) not null ,
    
    ParentCategoryCode int null

 );
 GO
  go

 CREATE TABLE Catalog.Items
 (
  ItemId int identity not null
   constraint PK_ItemId primary key(ItemId),

 Title nvarchar(150) not null,

  Score tinyint not null
     constraint CK_Score check(Score between 1 and 10),
     
     Description nvarchar(max) null,

     ListedAt datetime2(3) not null
      constraint DF_ListedAt default sysutcdatetime(),

      CatgoreyCode int not null,

      MemberID uniqueidentifier not null,

      WareHouseID int not null,

      InspectorEmployeeId uniqueidentifier not null,

 Specifications nvarchar(max) not null
   constraint CK_Item_Specifications CHECK (ISJSON(Specifications) = 1)

 );
 
 GO

 alter table Catalog.Items
  add constraint CK_Item_Inspector_Different_From_Seller
    CHECK (InspectorEmployeeId <> MemberID)
  go

 CREATE TABLE Catalog.Photo
 (
   ID int identity not null
    constraint PK_Photo primary key(ID),
     
     URL nvarchar(500) not null,

     IsMain BIT NOT NULL
        CONSTRAINT DF_Photo_IsMain DEFAULT 0,

     Position tinyint not null
      CONSTRAINT CK_Photo_Position
        CHECK (Position BETWEEN 1 AND 20),

     ItemID int not null,

     constraint UQ_Postion_ItemID unique(Position,ItemID)
  )
 
 GO
 

CREATE TABLE Auctions.Auction
(
    AuctionId INT IDENTITY(1,1) NOT NULL,
    ItemId INT NOT NULL,

    StartingPrice DECIMAL(12,2) NOT NULL,

    ReservePrice DECIMAL(12,2) NULL,

    BidIncrement DECIMAL(12,2) NOT NULL
        CONSTRAINT DF_Auction_BidIncrement DEFAULT 50.00,

    StartAt DATETIMEOFFSET NOT NULL,

    EndAt DATETIMEOFFSET NOT NULL,

    Status VARCHAR(10) NOT NULL
        CONSTRAINT DF_Auction_Status DEFAULT 'Draft',

    CONSTRAINT PK_Auction PRIMARY KEY (AuctionId),

    CONSTRAINT CK_Auction_StartingPrice
        CHECK (StartingPrice > 0),

    CONSTRAINT CK_Auction_ReservePrice
        CHECK (ReservePrice IS NULL OR ReservePrice >= StartingPrice),

    CONSTRAINT CK_Auction_BidIncrement
        CHECK (BidIncrement > 0),

    CONSTRAINT CK_Auction_EndAt
        CHECK (EndAt > StartAt),

    CONSTRAINT CK_Auction_Status
        CHECK (Status IN ('Draft', 'Live', 'Ended', 'Cancelled'))
);
GO

CREATE TABLE Auctions.Auctions_Follwers
(
FollowID int identity primary key,

MemberId uniqueidentifier not null,

ActionID int  not null,

FollowAt datetime2(3) not null
  constraint DF_FollowAt default sysutcdatetime(),
 
 constraint UQ_Member_Action unique(MemberId,ActionID)
);
go

CREATE TABLE Auctions.Bid
(
    BidId BIGINT IDENTITY(1,1) NOT NULL,

    AuctionId INT NOT NULL,

    MemberId UNIQUEIDENTIFIER NOT NULL,

    Amount DECIMAL(12,2) NOT NULL,

    PlacedAt DATETIME2(3) NOT NULL
        CONSTRAINT DF_Bid_PlacedAt DEFAULT SYSUTCDATETIME(),

    DeviceIp VARCHAR(45) NOT NULL,

    CONSTRAINT PK_Bid PRIMARY KEY (BidId),

    CONSTRAINT CK_Bid_Amount
        CHECK (Amount > 0),

    CONSTRAINT UQ_Bid_AuctionId_Amount
        UNIQUE (AuctionId, Amount)
);
GO

-- 3.1
ALTER TABLE 
ADD CONSTRAINT FK_Member_City
FOREIGN KEY (CityId)
REFERENCES Accounts.City(CityId);
GO

ALTER TABLE [Accounts].[Members]
ADD CONSTRAINT FK_Member_InvitedByMember
FOREIGN KEY ([InvitedByMemberId])
REFERENCES Accounts.Members([MemeberID]);
GO

alter table [Accounts].[Wallet]
 add constraint FK_MemberId
  foreign key (MemberId)
  references [Accounts].[Members]([MemeberID])
 GO


 alter table [Operations].[Employees]
  add constraint FK_MemberID
  foreign key (MemberID)
  references [Accounts].[Members]([MemeberID])
   GO

   alter table [Operations].[Employees]
  add constraint FK_WarehouseId
  foreign key (WarehouseId)
  references [Operations].[Warehouse](WarehouseId)
   GO


   ALTER TABLE [Operations].[Warehouse]
    ADD CONSTRAINT FK_cityId
     foreign key (cityId)
     references [Accounts].[City]([CityId])
       GO


    ALTER TABLE [Operations].[Warehouse]
    ADD CONSTRAINT FK_MangerId
     foreign key (MangerId)
     references [Operations].[Employees]([MemberID])
       GO


       ALTER TABLE [Catalog].[Categories]
        ADD CONSTRAINT FK_ParentCategoryCode
        foreign key (ParentCategoryCode)
        references [Catalog].[Categories]([Code])
         GO

         ALTER TABLE [Catalog].[Items]
          ADD CONSTRAINT FK_CatgoreyCode
          foreign key ([CatgoreyCode])
          references [Catalog].[Categories]([Code])
           GO

         ALTER TABLE [Catalog].[Items]
          ADD CONSTRAINT FK_MemberID
          foreign key ([MemberID])
          references [Accounts].[Members]([MemeberID])
           GO

         ALTER TABLE [Catalog].[Items]
          ADD CONSTRAINT FK_WareHouseID
          foreign key ([WareHouseID])
          references [Operations].[Warehouse]([WarehouseId])
           GO

            ALTER TABLE [Catalog].[Items]
          ADD CONSTRAINT FK_InspectorEmployeeId
          foreign key ([InspectorEmployeeId])
          references [Operations].[Employees]([MemberID])
           GO


           ALTER TABLE [Catalog].[Photo]
            ADD CONSTRAINT FK_ItemID
             foreign key ([ItemID])
             references [Catalog].[Items]([ItemId])
              GO


           ALTER TABLE [Auctions].[Auction]
            ADD CONSTRAINT FK_ItemId
             foreign key ([ItemId])
             references [Catalog].[Items]([ItemId])
              GO

        ALTER TABLE [Auctions].[Auctions_Follwers]
            ADD CONSTRAINT FK_MemberId
             foreign key ([MemberId])
             references [Accounts].[Members]([MemeberID])
              GO

              ALTER TABLE [Auctions].[Auctions_Follwers]
            ADD CONSTRAINT FK_ActionID
             foreign key ([ActionID])
             references [Auctions].[Auction]([AuctionId])
              GO

       ALTER TABLE [Auctions].[Bid]
            ADD CONSTRAINT FK_AuctionId
             foreign key ([AuctionId])
             references [Auctions].[Auction]([AuctionId])
              GO

             ALTER TABLE [Auctions].[Bid]
            ADD CONSTRAINT FK_MemberId_Bid
             foreign key ([MemberId])
             references [Accounts].[Members]([MemeberID])
              GO

              ALTER TABLE [Accounts].[Members]
               ADD AppLanguage CHAR(2) NOT NULL
                 CONSTRAINT DF_AppLanguage_Members DEFAULT 'AR' WITH VALUES
                 CONSTRAINT CK_AppLanguage_Members CHECK(AppLanguage IN ('AR','EN'))
                 GO

-- 3.3                 
ALTER TABLE [Catalog].[Items]
ADD IsFeatured BIT NOT NULL
    CONSTRAINT DF_Item_IsFeatured DEFAULT 0 WITH VALUES;
GO

EXEC sp_rename
    'Auctions.Bid.DeviceIP',
    'DeviceIp',
    'COLUMN';
GO

ALTER TABLE Operations.Warehouse
DROP CONSTRAINT [CK_Capacity]
GO

EXEC sp_rename
    'Operations.Warehouse.Capacity',
    'MaxItems',
    'COLUMN';
GO

ALTER TABLE Operations.Warehouse
ADD CONSTRAINT CK_Capacity CHECK([MaxItems]>0)
GO

ALTER TABLE [Accounts].[Members]
 ALTER COLUMN [FullName] NVARCHAR(150) NOT NULL
 GO

 ALTER TABLE Operations.Warehouse
DROP CONSTRAINT [CK_Capacity]
GO

 ALTER TABLE [Operations].[Warehouse]
 ALTER COLUMN [MaxItems] SMALLINT NOT NULL
 GO

 ALTER TABLE Operations.Warehouse
ADD CONSTRAINT CK_Capacity CHECK([MaxItems]>0)
GO

-- 3.7
ALTER TABLE [Catalog].[Categories]
ADD CONSTRAINT CK_Category_CommissionRate
CHECK (CommissionRate BETWEEN 0 AND 25);
GO

-- 3.8
ALTER TABLE Auctions.Auction
DROP CONSTRAINT CK_Auction_Status;
GO

-- 3.8
ALTER TABLE Auctions.Auction
DROP CONSTRAINT DF_Auction_Status;
GO

ALTER TABLE Auctions.Auction
ADD CONSTRAINT CK_Auction_Status
CHECK(Status IN ('Draft', 'Live', 'Ended', 'Cancelled', 'PendingReview'))
GO

-- 3.8
ALTER TABLE Auctions.Auction
ADD CONSTRAINT DF_Auction_Status
DEFAULT 'PendingReview' FOR Status;
GO

-- 3.9
ALTER TABLE Auctions.Auction
ADD BuyNowPrice DECIMAL(12,2) NULL;
GO

-- 3.9
ALTER TABLE Auctions.Auction WITH CHECK
ADD CONSTRAINT CK_Auction_BuyNowPrice
CHECK (BuyNowPrice IS NULL OR BuyNowPrice > StartingPrice);
GO

-- 3.10
ALTER TABLE [Accounts].[Members]
ADD CONSTRAINT UQ_Member_Mobile
UNIQUE (Mobile);
GO


-- 3.11
ALTER TABLE [Accounts].[Members]
ADD VerifiedAt DATETIME2(3) NULL;
GO

-- 3.11
ALTER TABLE [Accounts].[Members]
DROP CONSTRAINT DF_Member_IsVerified;
GO

-- 3.11
ALTER TABLE [Accounts].[Members]
DROP COLUMN IsVerified;
GO

CREATE SCHEMA Marketing;
GO

ALTER SCHEMA Marketing
TRANSFER [Auctions].[Auctions_Follwers];
GO

ALTER TABLE [Operations].[Warehouse]
ALTER COLUMN [MangerId] UNIQUEIDENTIFIER NULL
GO

ALTER TABLE Operations.Warehouse
ALTER COLUMN [MangmentStartAT] DATE NULL;
GO


