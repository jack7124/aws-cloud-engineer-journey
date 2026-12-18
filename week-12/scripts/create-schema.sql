-- Use an existing, isolated MySQL 8.4 database. Existing tables are left intact.
USE propertylite;

CREATE TABLE IF NOT EXISTS rets_property (
    L_ListingID VARCHAR(20) NOT NULL,
    L_City VARCHAR(50),
    L_State VARCHAR(50),
    L_Class VARCHAR(50),
    L_Type_ VARCHAR(50),
    L_SystemPrice INT,
    L_Status VARCHAR(50),
    YearBuilt INT,
    BathroomsHalf INT,
    MainLevelBedrooms INT,
    PoolPrivateYN VARCHAR(50),
    AttachedGarageYN VARCHAR(50),
    FireplaceYN VARCHAR(50),
    NewConstructionYN VARCHAR(50),

    PRIMARY KEY (L_ListingID),
    INDEX idx_city (L_City)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
