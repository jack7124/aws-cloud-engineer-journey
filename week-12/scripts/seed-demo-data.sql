-- Fictional fixtures only. Keep any row already using a demo key.
USE propertylite;

INSERT INTO rets_property (
    L_ListingID, L_City, L_State, L_Class, L_Type_, L_SystemPrice, L_Status,
    YearBuilt, BathroomsHalf, MainLevelBedrooms, PoolPrivateYN,
    AttachedGarageYN, FireplaceYN, NewConstructionYN
) VALUES
    ('DEMO_MI_001', 'Ann Arbor', 'MI', 'Residential', 'Single Family', 425000, 'Active', 1968, 0, 0, 'N', 'Y', 'Y', 'N'),
    ('DEMO_MI_002', 'Detroit', 'MI', 'Residential', 'Single Family', 146500, 'Active', 1926, 1, 3, 'N', 'N', 'N', 'N'),
    ('DEMO_MI_003', 'Rochester Hills', 'MI', 'Residential', 'Condo', 498000, 'Pending', 1991, 0, 1, 'N', 'Y', 'Y', 'N'),
    ('DEMO_MI_004', 'Grand Rapids', 'MI', 'Residential', 'Single Family', 275000, 'Sold', 1948, 1, 4, 'N', 'N', 'Y', 'N'),
    ('DEMO_MI_005', 'Lansing', 'MI', 'Residential', 'Single Family', 159900, 'Active', 1954, 0, 2, 'N', 'N', 'N', 'N'),
    ('DEMO_MI_006', 'Troy', 'MI', 'Residential', 'Condo', 380000, 'Active', 1977, 1, 0, 'N', 'Y', 'Y', 'N'),
    ('DEMO_MI_007', 'Birmingham', 'MI', 'Residential', 'Single Family', 795000, 'Active', 2009, 0, 3, 'Y', 'Y', 'Y', 'N'),
    ('DEMO_MI_008', 'Novi', 'MI', 'Residential', 'Single Family', 315000, 'Pending', 2002, 1, 1, 'N', 'Y', 'N', 'N'),
    ('DEMO_MI_009', 'Ann Arbor', 'MI', 'Residential', 'Condo', 317000, 'Sold', 2018, 0, 4, 'N', 'Y', 'Y', 'N'),
    ('DEMO_MI_010', 'Detroit', 'MI', 'Residential', 'Single Family', 223000, 'Active', 1939, 1, 2, 'N', 'N', 'Y', 'N'),
    ('DEMO_MI_011', 'Rochester Hills', 'MI', 'Residential', 'Single Family', 545900, 'Active', 1999, 0, 0, 'Y', 'Y', 'N', 'N'),
    ('DEMO_MI_012', 'Grand Rapids', 'MI', 'Residential', 'Condo', 319900, 'Active', 1985, 1, 3, 'N', 'Y', 'Y', 'N'),
    ('DEMO_MI_013', 'Lansing', 'MI', 'Residential', 'Single Family', 202500, 'Pending', 1961, 0, 1, 'N', 'N', 'Y', 'N'),
    ('DEMO_MI_014', 'Troy', 'MI', 'Residential', 'Single Family', 445000, 'Sold', 1994, 1, 4, 'N', 'Y', 'N', 'N'),
    ('DEMO_MI_015', 'Birmingham', 'MI', 'Residential', 'Condo', 639000, 'Active', 2012, 0, 2, 'N', 'Y', 'Y', 'N'),
    ('DEMO_MI_016', 'Novi', 'MI', 'Residential', 'Single Family', 485000, 'Active', 2020, 1, 0, 'Y', 'Y', 'Y', 'N'),
    ('DEMO_MI_017', 'Ann Arbor', 'MI', 'Residential', 'Single Family', 590000, 'Active', 2026, 0, 3, 'N', 'Y', 'N', 'Y'),
    ('DEMO_MI_018', 'Detroit', 'MI', 'Residential', 'Condo', 185000, 'Pending', 2010, 1, 1, 'N', 'Y', 'Y', 'N'),
    ('DEMO_MI_019', 'Rochester Hills', 'MI', 'Residential', 'Single Family', 325000, 'Sold', 1988, 0, 4, 'N', 'Y', 'Y', 'N'),
    ('DEMO_MI_020', 'Grand Rapids', 'MI', 'Residential', 'Single Family', 204000, 'Active', 1953, 1, 2, 'N', 'N', 'N', 'N'),
    ('DEMO_MI_021', 'Lansing', 'MI', 'Residential', 'Condo', 125000, 'Active', 1947, 0, 0, 'N', 'N', 'Y', 'N'),
    ('DEMO_MI_022', 'Troy', 'MI', 'Residential', 'Single Family', 269000, 'Active', 2004, 1, 3, 'N', 'Y', 'Y', 'N'),
    ('DEMO_MI_023', 'Birmingham', 'MI', 'Residential', 'Single Family', 910000, 'Pending', 2026, 0, 1, 'N', 'Y', 'N', 'Y'),
    ('DEMO_MI_024', 'Novi', 'MI', 'Residential', 'Condo', 572000, 'Sold', 2017, 1, 4, 'N', 'Y', 'Y', 'N')
ON DUPLICATE KEY UPDATE L_ListingID = L_ListingID;
