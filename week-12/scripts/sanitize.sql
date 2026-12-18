-- Week 12 PropertyLite
-- Database sanitization and preparation

USE propertylite;

-- Create a separate database for sanitized records

CREATE DATABASE IF NOT EXISTS propertylite_clean;

-- Define the sanitized property table

CREATE TABLE propertylite_clean.rets_property (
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


-- Copy approved fields and generate synthetic listing IDs

INSERT INTO propertylite_clean.rets_property (
    L_ListingID,
    L_City,
    L_State,
    L_Class,
    L_Type_,
    L_SystemPrice,
    L_Status,
    YearBuilt,
    BathroomsHalf,
    MainLevelBedrooms,
    PoolPrivateYN,
    AttachedGarageYN,
    FireplaceYN,
    NewConstructionYN
)
SELECT
    CONCAT('R', 100000 + ROW_NUMBER() OVER (ORDER BY id)),
    L_City,
    L_State,
    L_Class,
    L_Type_,
    L_SystemPrice,
    L_Status,
    YearBuilt,
    BathroomsHalf,
    MainLevelBedrooms,
    PoolPrivateYN,
    AttachedGarageYN,
    FireplaceYN,
    NewConstructionYN
FROM propertylite.rets_property;
