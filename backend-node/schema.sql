-- ========================================
-- CKEJA Real-Estate Database Schema (v2)
-- MySQL 8.0+ | UTF8MB4 | InnoDB
-- ========================================

DROP DATABASE IF EXISTS ckeja;
CREATE DATABASE ckeja CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE ckeja;

-- ========================================
-- 1. Users Table
-- ========================================
CREATE TABLE users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(100) NULL,
  email         VARCHAR(255) UNIQUE NOT NULL,
  password      VARCHAR(255) NOT NULL,
  role          ENUM('user', 'agent', 'admin') DEFAULT 'user',
  phone         VARCHAR(20) NULL,
  avatar        VARCHAR(255) NULL,
  is_active     TINYINT(1) DEFAULT 1,
  created_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at    TIMESTAMP NULL,

  INDEX idx_email (email),
  INDEX idx_role (role),
  INDEX idx_active (is_active)
) ENGINE=InnoDB;

-- ========================================
-- 2. Property Types (Optional)
-- ========================================
CREATE TABLE property_types (
  id   INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE
) ENGINE=InnoDB;

INSERT INTO property_types (name) VALUES
('Apartment'), ('House'), ('Condo'), ('Townhouse'),
('Villa'), ('Cabin'), ('Loft'), ('Duplex'), ('Penthouse');

-- ========================================
-- 3. Properties Table
-- ========================================
CREATE TABLE properties (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  title          VARCHAR(255) NOT NULL,
  slug           VARCHAR(255) UNIQUE NOT NULL,
  description    TEXT NULL,
  price          DECIMAL(14,2) NOT NULL,
  address        VARCHAR(255) NOT NULL,
  city           VARCHAR(100) NOT NULL,
  state          VARCHAR(100) NULL,
  zip_code       VARCHAR(20) NULL,
  country        VARCHAR(100) DEFAULT 'USA',
  
  bedrooms       TINYINT NOT NULL,
  bathrooms      TINYINT NOT NULL,
  area_sqft      INT NOT NULL, -- in square feet
  lot_size       DECIMAL(8,2) NULL, -- in acres
  year_built     YEAR NULL,
  
  type_id        INT NULL,
  status         ENUM('for_sale', 'sold', 'pending', 'rent') DEFAULT 'for_sale',
  featured       TINYINT(1) DEFAULT 0,
  views          INT DEFAULT 0,
  
  image_main     VARCHAR(255) NULL,
  images_gallery JSON NULL, -- e.g., '["img1.jpg","img2.jpg"]'
  
  user_id        INT NOT NULL,
  
  created_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at     TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  deleted_at     TIMESTAMP NULL,

  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  FOREIGN KEY (type_id) REFERENCES property_types(id) ON DELETE SET NULL,

  FULLTEXT INDEX ft_search (title, description, address, city),
  INDEX idx_city (city),
  INDEX idx_price (price),
  INDEX idx_bedrooms (bedrooms),
  INDEX idx_status (status),
  INDEX idx_featured (featured),
  INDEX idx_user (user_id)
) ENGINE=InnoDB;

-- ========================================
-- 4. Property Amenities (Many-to-Many)
-- ========================================
CREATE TABLE amenities (
  id   INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE property_amenities (
  property_id INT NOT NULL,
  amenity_id  INT NOT NULL,
  PRIMARY KEY (property_id, amenity_id),
  FOREIGN KEY (property_id) REFERENCES properties(id) ON DELETE CASCADE,
  FOREIGN KEY (amenity_id) REFERENCES amenities(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- Insert common amenities
INSERT INTO amenities (name) VALUES
('Pool'), ('Garage'), ('Gym'), ('Garden'), ('Balcony'),
('Fireplace'), ('Air Conditioning'), ('Heating'), ('Pet Friendly'),
('WiFi'), ('Security System'), ('Elevator'), ('Laundry');

-- ========================================
-- 5. Sample Data
-- ========================================

-- Admin User (password: "admin123")
INSERT INTO users (name, email, password, role, phone) VALUES
('Admin CKEJA', 'admin@ckeja.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', '+1234567890');

-- Regular Agent
INSERT INTO users (name, email, password, role, phone) VALUES
('Sarah Johnson', 'sarah@ckeja.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'agent', '+1987654321');

-- Sample Properties
INSERT INTO properties (
  title, slug, description, price, address, city, state, zip_code,
  bedrooms, bathrooms, area_sqft, year_built, type_id, status, featured,
  image_main, images_gallery, user_id
) VALUES
(
  'Luxury Downtown Penthouse',
  'luxury-downtown-penthouse',
  'Stunning 3-bed penthouse with 360° city views, private rooftop, and smart home system.',
  1850000.00,
  '100 Sky Tower, 12th Ave', 'New York', 'NY', '10001',
  3, 3, 2800, 2020, 9, 'for_sale', 1,
  '/uploads/penthouse-main.jpg',
  '["/uploads/p1-1.jpg","/uploads/p1-2.jpg","/uploads/p1-3.jpg"]',
  2
),
(
  'Cozy Family Home in Suburbs',
  'cozy-family-home-suburbs',
  'Perfect 4-bed home with large backyard, modern kitchen, and top-rated schools nearby.',
  685000.00,
  '456 Oakwood Drive', 'Los Angeles', 'CA', '90210',
  4, 3, 3200, 2018, 2, 'for_sale', 0,
  '/uploads/family-home.jpg',
  '["/uploads/f1-1.jpg","/uploads/f1-2.jpg"]',
  2
),
(
  'Beachfront Villa with Pool',
  'beachfront-villa-pool',
  'Exclusive 5-bed villa with infinity pool, direct beach access, and tropical garden.',
  2499000.00,
  '789 Coral Reef Rd', 'Miami', 'FL', '33139',
  5, 4, 4500, 2022, 5, 'for_sale', 1,
  '/uploads/villa-main.jpg',
  '["/uploads/v1-1.jpg","/uploads/v1-2.jpg","/uploads/v1-3.jpg","/uploads/v1-4.jpg"]',
  2
);

-- Link amenities to first property
INSERT INTO property_amenities (property_id, amenity_id)
SELECT p.id, a.id
FROM properties p, amenities a
WHERE p.slug = 'luxury-downtown-penthouse'
  AND a.name IN ('Gym', 'Balcony', 'WiFi', 'Security System', 'Elevator');

-- ========================================
-- 6. Views (Optional - for performance)
-- ========================================
CREATE VIEW v_active_properties AS
SELECT 
  p.*, u.name AS agent_name, u.phone AS agent_phone,
  pt.name AS property_type
FROM properties p
JOIN users u ON p.user_id = u.id
LEFT JOIN property_types pt ON p.type_id = pt.id
WHERE p.deleted_at IS NULL AND p.status = 'for_sale';