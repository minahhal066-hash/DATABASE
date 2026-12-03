DROP DATABASE IF EXISTS aromatique_roastery;
CREATE DATABASE aromatique_roastery;
USE aromatique_roastery;

-- 1. Users Table
CREATE TABLE users (
    user_id VARCHAR(20) PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    role ENUM('ADMIN', 'STORE_MANAGER', 'BEAN_ANALYST', 'VENDOR', 'CUSTOMER', 'GUEST') NOT NULL,
    email VARCHAR(120) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    specialty VARCHAR(150)
);

-- 2. Coffee Bean Lots Table
CREATE TABLE coffee_bean_lots (
    bean_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    origin VARCHAR(80) NOT NULL,
    category VARCHAR(80) NOT NULL,
    caffeine VARCHAR(30) NOT NULL,
    roast VARCHAR(30) NOT NULL,
    price DECIMAL(8,2) NOT NULL,
    stock DECIMAL(8,2) NOT NULL DEFAULT 0,
    sold DECIMAL(8,2) NOT NULL DEFAULT 0,
    notes TEXT,
    image_url TEXT
);

-- 3. Orders Table
CREATE TABLE orders (
    order_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    order_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 4. Order Items Table
CREATE TABLE order_items (
    item_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id VARCHAR(20) NOT NULL,
    bean_id VARCHAR(20) NOT NULL,
    qty_kg DECIMAL(8,2) NOT NULL,
    caffeine_pref VARCHAR(60),
    allergy_note VARCHAR(255),
    line_total DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    FOREIGN KEY (bean_id) REFERENCES coffee_bean_lots(bean_id) ON DELETE CASCADE
);

-- 5. Stock Proposals Table (Bean Analyst -> Store Manager -> Vendor)
CREATE TABLE stock_proposals (
    req_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    origin VARCHAR(80) NOT NULL,
    category VARCHAR(80) NOT NULL,
    caffeine VARCHAR(30) NOT NULL,
    roast VARCHAR(30) NOT NULL,
    price DECIMAL(8,2) NOT NULL,
    stock_kg DECIMAL(8,2) NOT NULL,
    submitted_by VARCHAR(100),
    analyst_approved BOOLEAN DEFAULT FALSE,
    manager_approved BOOLEAN DEFAULT FALSE,
    sent_to_vendor BOOLEAN DEFAULT FALSE,
    admin_approved BOOLEAN DEFAULT FALSE,
    published BOOLEAN DEFAULT FALSE
);

-- 6. Direct Messages Table
CREATE TABLE direct_messages (
    message_id INT AUTO_INCREMENT PRIMARY KEY,
    thread_key VARCHAR(60) NOT NULL,
    sender_id VARCHAR(20) NOT NULL,
    sender_name VARCHAR(100) NOT NULL,
    message_text TEXT NOT NULL,
    sent_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (sender_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- 7. Vendor Shipments Table
CREATE TABLE vendor_shipments (
    shipment_id VARCHAR(20) PRIMARY KEY,
    req_id VARCHAR(20) NULL,
    vendor_name VARCHAR(100),
    bean_name VARCHAR(120),
    qty_kg DECIMAL(8,2),
    eta VARCHAR(60),
    status VARCHAR(40)
);

-- 8. Activity Logs Table
CREATE TABLE activity_logs (
    act_id VARCHAR(30) PRIMARY KEY,
    act_type VARCHAR(30),
    act_text TEXT,
    act_time VARCHAR(40),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Seed Users
INSERT INTO users (user_id, full_name, role, email, password_hash, specialty) VALUES
('ADM-001', 'Admin (Minah)', 'ADMIN', 'admin@aromatique.coffee', 'minah123', 'System Governance & Approvals'),
('MGR-001', 'Store Manager (Aleena)', 'STORE_MANAGER', 'manager@aromatique.coffee', 'aleena123', 'Catalog CRUD & Vendor Dispatch'),
('ANL-001', 'Bean Analyst', 'BEAN_ANALYST', 'analyst@aromatique.coffee', 'analyst123', 'Step-1 Quality & Caffeine Review'),
('VND-001', 'Vendor', 'VENDOR', 'vendor@aromatique.coffee', 'vendor123', 'Incoming Bean Shipments'),
('CUST-101', 'Ibtesaam', 'CUSTOMER', 'ibtesaam@aromatique.coffee', 'ibtesaam123', 'Customer Account'),
('CUST-102', 'Emaan', 'CUSTOMER', 'emaan@aromatique.coffee', 'emaan123', 'Customer Account'),
('CUST-103', 'Mishaal', 'CUSTOMER', 'mishaal@aromatique.coffee', 'mishaal123', 'Customer Account'),
('CUST-104', 'Maham', 'CUSTOMER', 'maham@aromatique.coffee', 'maham123', 'Customer Account'),
('GUEST-000', 'Guest', 'GUEST', 'guest@aromatique.coffee', '', 'Public Catalog View (No password)');

-- Seed 100 Coffee Bean Lots
INSERT INTO coffee_bean_lots (bean_id, name, origin, category, caffeine, roast, price, stock, sold, notes, image_url) VALUES
('BN-101', 'Ethiopia Floral Gold', 'Ethiopia', 'Fruity & Floral', 'Medium', 'Light', 26.00, 20.00, 8.00, 'Jasmine, peach, sweet lemon', 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=860&q=80&lot=1'),
('BN-102', 'Vietnam Strong Boost', 'Vietnam', 'Strong & High Caffeine', 'High', 'Dark', 19.00, 27.00, 13.00, 'Dark cocoa, bold crema, roasted malt', 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=865&q=80&lot=2'),
('BN-103', 'Colombia Smooth Velvet', 'Colombia', 'Stress Relief & Smooth', 'Low', 'Medium', 24.00, 34.00, 18.00, 'Caramel honey, soft almond, silky', 'https://images.unsplash.com/photo-1509042239860-f550ce710b93?auto=format&fit=crop&w=870&q=80&lot=3'),
('BN-104', 'Brazil Hazelnut Classic', 'Brazil', 'Nutty & Chocolatey', 'Medium', 'Medium', 21.00, 41.00, 23.00, 'Roasted hazelnut, milk chocolate, toffee', 'https://images.unsplash.com/photo-1442512595331-e89e73853f31?auto=format&fit=crop&w=875&q=80&lot=4'),
('BN-105', 'Peru Gentle Night Decaf', 'Peru', 'Decaf & Wellness', 'Decaf', 'Medium', 22.00, 48.00, 28.00, 'Brown sugar, baked apple, clean finish', 'https://images.unsplash.com/photo-1511920170033-f8396924c348?auto=format&fit=crop&w=880&q=80&lot=5'),
('BN-106', 'Kenya Wild Berry', 'Kenya', 'Fruity & Floral', 'High', 'Light', 29.00, 55.00, 33.00, 'Blackcurrant, grapefruit, crisp finish', 'https://images.unsplash.com/photo-1559525839-b184a4d698c7?auto=format&fit=crop&w=885&q=80&lot=6'),
('BN-107', 'Guatemala Power Espresso', 'Guatemala', 'Strong & High Caffeine', 'High', 'Espresso', 27.00, 62.00, 8.00, 'Molasses, dark cherry, thick crema', 'https://images.unsplash.com/photo-1497935586351-b67a49e012bf?auto=format&fit=crop&w=890&q=80&lot=7'),
('BN-108', 'Sumatra Calm Forest', 'Indonesia', 'Stress Relief & Smooth', 'Low', 'Dark', 25.00, 24.00, 13.00, 'Warm spice, dark cocoa, low acidity', 'https://images.unsplash.com/photo-1521302080334-4bebac2763a6?auto=format&fit=crop&w=895&q=80&lot=8'),
('BN-109', 'Costa Rica Golden Almond', 'Costa Rica', 'Nutty & Chocolatey', 'Medium', 'Medium', 23.00, 31.00, 18.00, 'Toasted almond, vanilla, smooth body', 'https://images.unsplash.com/photo-1518057131176-b41249b6c722?auto=format&fit=crop&w=900&q=80&lot=9'),
('BN-110', 'Mexico Evening Calm Decaf', 'Mexico', 'Decaf & Wellness', 'Decaf', 'Light', 20.00, 38.00, 23.00, 'Cinnamon, cane sugar, soothing', 'https://images.unsplash.com/photo-1507133750040-4a8f57021571?auto=format&fit=crop&w=905&q=80&lot=10'),
('BN-111', 'India Mellow Dusk', 'India', 'Stress Relief & Smooth', 'Low', 'Dark', 22.00, 45.00, 28.00, 'Clove, roasted oat, gentle finish', 'https://images.unsplash.com/photo-1461023058943-07fcbe16d735?auto=format&fit=crop&w=910&q=80&lot=11'),
('BN-112', 'Panama Honey Blossom', 'Panama', 'Fruity & Floral', 'Medium', 'Light', 36.00, 52.00, 33.00, 'Honeysuckle, mandarin, tea-like', 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?auto=format&fit=crop&w=915&q=80&lot=12'),
('BN-113', 'Uganda Double Kick', 'Uganda', 'Strong & High Caffeine', 'High', 'Dark', 18.00, 59.00, 8.00, 'Bittersweet chocolate, smoky, strong', 'https://images.unsplash.com/photo-1541167760496-1628856ab772?auto=format&fit=crop&w=920&q=80&lot=13'),
('BN-114', 'Honduras Sweet Cocoa', 'Honduras', 'Nutty & Chocolatey', 'Medium', 'Medium', 21.00, 21.00, 13.00, 'Cocoa powder, walnut, creamy', 'https://images.unsplash.com/photo-1512568400610-62da28da8a13?auto=format&fit=crop&w=925&q=80&lot=14'),
('BN-115', 'Nicaragua Soft Caramel', 'Nicaragua', 'Stress Relief & Smooth', 'Low', 'Medium', 23.00, 28.00, 18.00, 'Butterscotch, pear, balanced', 'https://images.unsplash.com/photo-1587734195503-904fca47e0e9?auto=format&fit=crop&w=930&q=80&lot=15'),
('BN-116', 'Colombia Sugar Cane Decaf', 'Colombia', 'Decaf & Wellness', 'Decaf', 'Medium', 24.00, 35.00, 23.00, 'Panela sugar, milk cocoa, soft', 'https://images.unsplash.com/photo-1610889556528-9a770e32642f?auto=format&fit=crop&w=935&q=80&lot=16'),
('BN-117', 'Rwanda Red Plum', 'Rwanda', 'Fruity & Floral', 'Medium', 'Light', 27.00, 42.00, 28.00, 'Red plum, hibiscus, bright aroma', 'https://images.unsplash.com/photo-1568649929103-28ffbefaca1e?auto=format&fit=crop&w=940&q=80&lot=17'),
('BN-118', 'Italy Dark Roast Crema', 'Brazil & India', 'Strong & High Caffeine', 'High', 'Espresso', 25.00, 49.00, 33.00, 'Toasted walnut, dark fudge, rich', 'https://images.unsplash.com/photo-1498804103079-a6351b050096?auto=format&fit=crop&w=945&q=80&lot=18'),
('BN-119', 'El Salvador Praline Cup', 'El Salvador', 'Nutty & Chocolatey', 'Medium', 'Medium', 24.00, 56.00, 8.00, 'Praline, nougat, sweet finish', 'https://images.unsplash.com/photo-1504630083233-141877516e96?auto=format&fit=crop&w=950&q=80&lot=19'),
('BN-120', 'Ethiopia Berry Sunrise', 'Ethiopia', 'Fruity & Floral', 'Medium', 'Light', 28.00, 63.00, 13.00, 'Blueberry, rosewater, vibrant', 'https://images.unsplash.com/photo-1522992319-0365e5f11656?auto=format&fit=crop&w=955&q=80&lot=20'),
('BN-121', 'Java Deep Earth', 'Indonesia', 'Strong & High Caffeine', 'High', 'Dark', 23.00, 25.00, 18.00, 'Dark chocolate, earthy spice, bold', 'https://images.unsplash.com/photo-1517701550927-30cf4ba1dba5?auto=format&fit=crop&w=960&q=80&lot=21'),
('BN-122', 'Bolivia Vanilla Cream', 'Bolivia', 'Stress Relief & Smooth', 'Low', 'Light', 26.00, 32.00, 23.00, 'Vanilla cream, yellow apple, delicate', 'https://images.unsplash.com/photo-1551030173-122aabc4489c?auto=format&fit=crop&w=965&q=80&lot=22'),
('BN-123', 'Brazil Decaf Chocolate', 'Brazil', 'Decaf & Wellness', 'Decaf', 'Dark', 21.00, 39.00, 28.00, 'Dark truffle, roasted peanut, smooth', 'https://images.unsplash.com/photo-1514066558159-fc8c737ef259?auto=format&fit=crop&w=970&q=80&lot=23'),
('BN-124', 'Tanzania Citrus Spark', 'Tanzania', 'Fruity & Floral', 'High', 'Light', 27.00, 46.00, 33.00, 'Sweet orange, lemon blossom, lively', 'https://images.unsplash.com/photo-1585238342024-78d387f4a707?auto=format&fit=crop&w=975&q=80&lot=24'),
('BN-125', 'Peru Toasted Pecan', 'Peru', 'Nutty & Chocolatey', 'Medium', 'Medium', 22.00, 53.00, 8.00, 'Toasted pecan, brown butter, clean', 'https://images.unsplash.com/photo-1459755486867-b55449bb39ff?auto=format&fit=crop&w=980&q=80&lot=25'),
('BN-126', 'India Bold Morning', 'India', 'Strong & High Caffeine', 'High', 'Espresso', 20.00, 60.00, 13.00, 'Roasted cacao, peppery kick, heavy', 'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?auto=format&fit=crop&w=985&q=80&lot=26'),
('BN-127', 'Hawaii Kona Breeze', 'USA (Hawaii)', 'Stress Relief & Smooth', 'Low', 'Medium', 39.00, 22.00, 18.00, 'Macadamia nut, brown sugar, silky', 'https://images.unsplash.com/photo-1485808191679-5f86510681a2?auto=format&fit=crop&w=990&q=80&lot=27'),
('BN-128', 'Guatemala Decaf Velvet', 'Guatemala', 'Decaf & Wellness', 'Decaf', 'Medium', 24.00, 29.00, 23.00, 'Stewed apple, milk chocolate, calm', 'https://images.unsplash.com/photo-1503481766315-7a586b20f66d?auto=format&fit=crop&w=995&q=80&lot=28'),
('BN-129', 'Burundi Sweet Cherry', 'Burundi', 'Fruity & Floral', 'Medium', 'Light', 26.00, 36.00, 28.00, 'Sweet cherry, honey, floral', 'https://images.unsplash.com/photo-1524350876685-274059332603?auto=format&fit=crop&w=1000&q=80&lot=29'),
('BN-130', 'Mexico Choco Almond', 'Mexico', 'Nutty & Chocolatey', 'Medium', 'Dark', 22.00, 43.00, 33.00, 'Spiced chocolate, roasted almond', 'https://images.unsplash.com/photo-1493857671505-72967e2e2760?auto=format&fit=crop&w=1005&q=80&lot=30'),
('BN-131', 'Vietnam Midnight Rocket', 'Vietnam', 'Strong & High Caffeine', 'High', 'Dark', 19.00, 50.00, 8.00, 'Charred cacao, intense caffeine, thick', 'https://images.unsplash.com/photo-1511537190424-bbbab87ac5eb?auto=format&fit=crop&w=1010&q=80&lot=31'),
('BN-132', 'Papua New Guinea Silk', 'Papua New Guinea', 'Stress Relief & Smooth', 'Low', 'Medium', 25.00, 57.00, 13.00, 'Sweet mango, cocoa butter, gentle', 'https://images.unsplash.com/photo-1525193612562-0ec53b0e5d7c?auto=format&fit=crop&w=1015&q=80&lot=32'),
('BN-133', 'Ethiopia Decaf Peach', 'Ethiopia', 'Decaf & Wellness', 'Decaf', 'Light', 26.00, 64.00, 18.00, 'White peach, chamomile, light', 'https://images.unsplash.com/photo-1507915135761-41a0a222c709?auto=format&fit=crop&w=1020&q=80&lot=33'),
('BN-134', 'Kenya Tropical Mango', 'Kenya', 'Fruity & Floral', 'High', 'Light', 30.00, 26.00, 23.00, 'Ripe mango, passionfruit, juicy', 'https://images.unsplash.com/photo-1453614512568-c4024d13c247?auto=format&fit=crop&w=1025&q=80&lot=34'),
('BN-135', 'Colombia Peanut Brittle', 'Colombia', 'Nutty & Chocolatey', 'Medium', 'Medium', 23.00, 33.00, 28.00, 'Peanut brittle, caramel, rich', 'https://images.unsplash.com/photo-1516486392848-8b67ef89f113?auto=format&fit=crop&w=1030&q=80&lot=35'),
('BN-136', 'Ecuador Cloud Mist', 'Ecuador', 'Fruity & Floral', 'Medium', 'Light', 31.00, 40.00, 33.00, 'Orange blossom, apricot, clean', 'https://images.unsplash.com/photo-1529892485617-25f63cd7b1e9?auto=format&fit=crop&w=1035&q=80&lot=36'),
('BN-137', 'Brazil Espresso Tiger', 'Brazil', 'Strong & High Caffeine', 'High', 'Espresso', 24.00, 47.00, 8.00, 'Hazel crema, dark chocolate, punchy', 'https://images.unsplash.com/photo-1534778101976-62847782c213?auto=format&fit=crop&w=1040&q=80&lot=37'),
('BN-138', 'Jamaica Blue Mountain', 'Jamaica', 'Stress Relief & Smooth', 'Low', 'Medium', 42.00, 54.00, 13.00, 'Sweet herbs, cream, ultra-smooth', 'https://images.unsplash.com/photo-1544787219-7f47ccb76574?auto=format&fit=crop&w=1045&q=80&lot=38'),
('BN-139', 'Costa Rica Decaf Honey', 'Costa Rica', 'Decaf & Wellness', 'Decaf', 'Medium', 25.00, 61.00, 18.00, 'Golden honey, toasted oat, relaxing', 'https://images.unsplash.com/photo-1556742502-ec7c0e9f34b1?auto=format&fit=crop&w=1050&q=80&lot=39'),
('BN-140', 'Yemen Mocha Spice', 'Yemen', 'Nutty & Chocolatey', 'Medium', 'Medium', 37.00, 23.00, 23.00, 'Dried fig, dark cocoa, cardamom', 'https://images.unsplash.com/photo-1561882468-9110e03e0f78?auto=format&fit=crop&w=860&q=80&lot=40'),
('BN-141', 'Uganda Morning Thunder', 'Uganda', 'Strong & High Caffeine', 'High', 'Dark', 19.00, 30.00, 28.00, 'Espresso roast, bitter cocoa, bold', 'https://images.unsplash.com/photo-1570968915860-54d5c301fa9f?auto=format&fit=crop&w=865&q=80&lot=41'),
('BN-142', 'Bali Sunset Smooth', 'Indonesia', 'Stress Relief & Smooth', 'Low', 'Medium', 26.00, 37.00, 33.00, 'Brown sugar, vanilla, soft finish', 'https://images.unsplash.com/photo-1574914629385-46448b767aec?auto=format&fit=crop&w=870&q=80&lot=42'),
('BN-143', 'Panama Citrus Petal', 'Panama', 'Fruity & Floral', 'Medium', 'Light', 34.00, 44.00, 8.00, 'Tangerine, white tea, sweet', 'https://images.unsplash.com/photo-1577968897966-3d4325b36b61?auto=format&fit=crop&w=875&q=80&lot=43'),
('BN-144', 'Honduras Decaf Fudge', 'Honduras', 'Decaf & Wellness', 'Decaf', 'Dark', 22.00, 51.00, 13.00, 'Chocolate fudge, toasted nut, zero jitters', 'https://images.unsplash.com/photo-1578314675249-a6910f80cc4e?auto=format&fit=crop&w=880&q=80&lot=44'),
('BN-145', 'Nicaragua Chestnut Roast', 'Nicaragua', 'Nutty & Chocolatey', 'Medium', 'Medium', 23.00, 58.00, 18.00, 'Sweet chestnut, cocoa nibs, balanced', 'https://images.unsplash.com/photo-1580933073521-dc49ac0d4e6a?auto=format&fit=crop&w=885&q=80&lot=45'),
('BN-146', 'Ethiopia Rose & Apricot', 'Ethiopia', 'Fruity & Floral', 'Medium', 'Light', 28.00, 20.00, 23.00, 'Apricot jam, rose petal, bright', 'https://images.unsplash.com/photo-1587080413959-06b859fb107d?auto=format&fit=crop&w=890&q=80&lot=46'),
('BN-147', 'Guatemala Lava Dark', 'Guatemala', 'Strong & High Caffeine', 'High', 'Dark', 26.00, 27.00, 28.00, 'Smoky cacao, roasted walnut, strong', 'https://images.unsplash.com/photo-1595434091143-b375ced5fe5c?auto=format&fit=crop&w=895&q=80&lot=47'),
('BN-148', 'Peru Andes Calm', 'Peru', 'Stress Relief & Smooth', 'Low', 'Light', 22.00, 34.00, 33.00, 'Sweet pear, almond milk, mild', 'https://images.unsplash.com/photo-1596952954288-16862d37405b?auto=format&fit=crop&w=900&q=80&lot=48'),
('BN-149', 'Kenya Decaf Berry', 'Kenya', 'Decaf & Wellness', 'Decaf', 'Medium', 27.00, 41.00, 8.00, 'Red currant, caramel, crisp', 'https://images.unsplash.com/photo-1600093463592-8e36ae95ef56?auto=format&fit=crop&w=905&q=80&lot=49'),
('BN-150', 'Brazil Mocha Nougat', 'Brazil', 'Nutty & Chocolatey', 'Medium', 'Espresso', 22.00, 48.00, 13.00, 'Creamy nougat, hazelnut, sweet', 'https://images.unsplash.com/photo-1606791422814-b32c705e3e2f?auto=format&fit=crop&w=910&q=80&lot=50'),
('BN-151', 'India Tiger Espresso', 'India', 'Strong & High Caffeine', 'High', 'Espresso', 21.00, 55.00, 18.00, 'Dark spice, heavy body, high energy', 'https://images.unsplash.com/photo-1611162458324-aae1eb4129a4?auto=format&fit=crop&w=915&q=80&lot=51'),
('BN-152', 'Colombia Honey Dew', 'Colombia', 'Fruity & Floral', 'Medium', 'Light', 26.00, 62.00, 23.00, 'Honeydew melon, cane sugar, fresh', 'https://images.unsplash.com/photo-1611564494260-6f21b80af7ea?auto=format&fit=crop&w=920&q=80&lot=52'),
('BN-153', 'Sumatra Velvet Night', 'Indonesia', 'Stress Relief & Smooth', 'Low', 'Dark', 25.00, 24.00, 28.00, 'Earthy cocoa, sweet tobacco, calm', 'https://images.unsplash.com/photo-1614350292382-c448d0110dfa?auto=format&fit=crop&w=925&q=80&lot=53'),
('BN-154', 'Mexico Decaf Cinnamon', 'Mexico', 'Decaf & Wellness', 'Decaf', 'Medium', 21.00, 31.00, 33.00, 'Sweet cinnamon, baked pear, cozy', 'https://images.unsplash.com/photo-1618576230663-9714aecfb99a?auto=format&fit=crop&w=930&q=80&lot=54'),
('BN-155', 'El Salvador Walnut Cream', 'El Salvador', 'Nutty & Chocolatey', 'Medium', 'Medium', 24.00, 38.00, 8.00, 'Candied walnut, milk chocolate', 'https://images.unsplash.com/photo-1620916566398-39f1143ab7be?auto=format&fit=crop&w=935&q=80&lot=55'),
('BN-156', 'Rwanda Hibiscus Bloom', 'Rwanda', 'Fruity & Floral', 'Medium', 'Light', 27.00, 45.00, 13.00, 'Hibiscus tea, cranberry, sparkling', 'https://images.unsplash.com/photo-1621555470436-d36e9683bae5?auto=format&fit=crop&w=940&q=80&lot=56'),
('BN-157', 'Vietnam Bold Gold', 'Vietnam', 'Strong & High Caffeine', 'High', 'Dark', 20.00, 52.00, 18.00, 'Roasted coffee bean, dark caramel', 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?auto=format&fit=crop&w=945&q=80&lot=57'),
('BN-158', 'Costa Rica Velvet Peace', 'Costa Rica', 'Stress Relief & Smooth', 'Low', 'Medium', 24.00, 59.00, 23.00, 'Maple syrup, toasted cashew, soft', 'https://images.unsplash.com/photo-1447933601403-0c6688de566e?auto=format&fit=crop&w=950&q=80&lot=58'),
('BN-159', 'Brazil Decaf Hazelnut', 'Brazil', 'Decaf & Wellness', 'Decaf', 'Medium', 22.00, 21.00, 28.00, 'Sweet hazelnut, cocoa, smooth', 'https://images.unsplash.com/photo-1509785307050-d4066910ec1e?auto=format&fit=crop&w=955&q=80&lot=59'),
('BN-160', 'Tanzania Kilimanjaro Gold', 'Tanzania', 'Nutty & Chocolatey', 'Medium', 'Medium', 26.00, 28.00, 33.00, 'Dark chocolate, roasted almond, clean', 'https://images.unsplash.com/photo-1510591509098-f4fdc6d0ff04?auto=format&fit=crop&w=960&q=80&lot=60'),
('BN-161', 'Kenya High Peak Boost', 'Kenya', 'Strong & High Caffeine', 'High', 'Medium', 29.00, 35.00, 8.00, 'Blackberry, dark cocoa, energetic', 'https://images.unsplash.com/photo-1513558161293-cdaf765ed2fd?auto=format&fit=crop&w=965&q=80&lot=61'),
('BN-162', 'Ethiopia Lemon Blossom', 'Ethiopia', 'Fruity & Floral', 'Medium', 'Light', 27.00, 42.00, 13.00, 'Candied lemon, jasmine, silky', 'https://images.unsplash.com/photo-1515442261605-65987783cb6a?auto=format&fit=crop&w=970&q=80&lot=62'),
('BN-163', 'Bolivia Gentle Breeze', 'Bolivia', 'Stress Relief & Smooth', 'Low', 'Light', 25.00, 49.00, 18.00, 'Sweet oat, honey, low acid', 'https://images.unsplash.com/photo-1517256064527-09c73fc73e38?auto=format&fit=crop&w=975&q=80&lot=63'),
('BN-164', 'Peru Decaf Caramel', 'Peru', 'Decaf & Wellness', 'Decaf', 'Medium', 23.00, 56.00, 23.00, 'Soft caramel, vanilla, soothing', 'https://images.unsplash.com/photo-1519532059956-a63a37af5deb?auto=format&fit=crop&w=980&q=80&lot=64'),
('BN-165', 'Guatemala Cocoa Nib', 'Guatemala', 'Nutty & Chocolatey', 'Medium', 'Dark', 25.00, 63.00, 28.00, 'Cacao nibs, hazelnut, rich', 'https://images.unsplash.com/photo-1520031441872-265e4ff70366?auto=format&fit=crop&w=985&q=80&lot=65'),
('BN-166', 'Uganda Robusta Charge', 'Uganda', 'Strong & High Caffeine', 'High', 'Espresso', 19.00, 25.00, 33.00, 'Intense roast, dark cocoa, wake-up', 'https://images.unsplash.com/photo-1521017432531-fbd92d768814?auto=format&fit=crop&w=990&q=80&lot=66'),
('BN-167', 'Panama Strawberry Mist', 'Panama', 'Fruity & Floral', 'Medium', 'Light', 35.00, 32.00, 8.00, 'Wild strawberry, floral, sweet', 'https://images.unsplash.com/photo-1523942839745-7848c839b661?auto=format&fit=crop&w=995&q=80&lot=67'),
('BN-168', 'Nicaragua Smooth Dusk', 'Nicaragua', 'Stress Relief & Smooth', 'Low', 'Medium', 23.00, 39.00, 13.00, 'Milk caramel, almond, relaxing', 'https://images.unsplash.com/photo-1525480122447-64809d765ec4?auto=format&fit=crop&w=1000&q=80&lot=68'),
('BN-169', 'Colombia Decaf Cocoa', 'Colombia', 'Decaf & Wellness', 'Decaf', 'Dark', 24.00, 46.00, 18.00, 'Hot cocoa, brown sugar, gentle', 'https://images.unsplash.com/photo-1528735602780-2552fd46c7af?auto=format&fit=crop&w=1005&q=80&lot=69'),
('BN-170', 'Honduras Toffee Nut', 'Honduras', 'Nutty & Chocolatey', 'Medium', 'Medium', 22.00, 53.00, 23.00, 'English toffee, pecan, sweet', 'https://images.unsplash.com/photo-1530373239216-42518e6b4063?auto=format&fit=crop&w=1010&q=80&lot=70'),
('BN-171', 'Ethiopia Dark Espresso', 'Ethiopia', 'Strong & High Caffeine', 'High', 'Espresso', 28.00, 60.00, 28.00, 'Berry jam, dark chocolate, bold', 'https://images.unsplash.com/photo-1532009324734-20a7a5813719?auto=format&fit=crop&w=1015&q=80&lot=71'),
('BN-172', 'Burundi Mandarin Sweet', 'Burundi', 'Fruity & Floral', 'Medium', 'Light', 26.00, 22.00, 33.00, 'Mandarin orange, honey, crisp', 'https://images.unsplash.com/photo-1534040385115-33dcb3acba5b?auto=format&fit=crop&w=1020&q=80&lot=72'),
('BN-173', 'Java Mellow Reserve', 'Indonesia', 'Stress Relief & Smooth', 'Low', 'Dark', 24.00, 29.00, 8.00, 'Sweet cedar, cocoa, smooth', 'https://images.unsplash.com/photo-1541167760496-1628856ab772?auto=format&fit=crop&w=1025&q=80&lot=73'),
('BN-174', 'Guatemala Decaf Honey', 'Guatemala', 'Decaf & Wellness', 'Decaf', 'Light', 24.00, 36.00, 13.00, 'Wildflower honey, apple, light', 'https://images.unsplash.com/photo-1542990253-0d0f5be5f0ed?auto=format&fit=crop&w=1030&q=80&lot=74'),
('BN-175', 'Brazil Cashew Cream', 'Brazil', 'Nutty & Chocolatey', 'Medium', 'Medium', 21.00, 43.00, 18.00, 'Roasted cashew, milk chocolate', 'https://images.unsplash.com/photo-1545665277-5937489579f2?auto=format&fit=crop&w=1035&q=80&lot=75'),
('BN-176', 'Vietnam Turbo Roast', 'Vietnam', 'Strong & High Caffeine', 'High', 'Dark', 18.00, 50.00, 23.00, 'Extra strong, dark roast, bold', 'https://images.unsplash.com/photo-1549651186-96ce6b871180?auto=format&fit=crop&w=1040&q=80&lot=76'),
('BN-177', 'Ecuador Jasmine Valley', 'Ecuador', 'Fruity & Floral', 'Medium', 'Light', 30.00, 57.00, 28.00, 'White jasmine, peach, delicate', 'https://images.unsplash.com/photo-1550681560-af9bc1cb339e?auto=format&fit=crop&w=1045&q=80&lot=77'),
('BN-178', 'Hawaii Smooth Kona', 'USA (Hawaii)', 'Stress Relief & Smooth', 'Low', 'Medium', 38.00, 64.00, 33.00, 'Buttery macadamia, vanilla, calm', 'https://images.unsplash.com/photo-1551030173-122aabc4489c?auto=format&fit=crop&w=1050&q=80&lot=78'),
('BN-179', 'Ethiopia Decaf Vanilla', 'Ethiopia', 'Decaf & Wellness', 'Decaf', 'Medium', 26.00, 26.00, 8.00, 'Vanilla pod, sweet berry, calm', 'https://images.unsplash.com/photo-1553909489-cd47e0907980?auto=format&fit=crop&w=860&q=80&lot=79'),
('BN-180', 'Mexico Pecan Fudge', 'Mexico', 'Nutty & Chocolatey', 'Medium', 'Dark', 22.00, 33.00, 13.00, 'Chocolate fudge, toasted pecan', 'https://images.unsplash.com/photo-1556742049-0cfed4f6a45d?auto=format&fit=crop&w=865&q=80&lot=80'),
('BN-181', 'Colombia Strong Peak', 'Colombia', 'Strong & High Caffeine', 'High', 'Espresso', 25.00, 40.00, 18.00, 'Dark caramel, espresso crema, bold', 'https://images.unsplash.com/photo-1559496417-e7f25cb247f3?auto=format&fit=crop&w=870&q=80&lot=81'),
('BN-182', 'Tanzania Passion Berry', 'Tanzania', 'Fruity & Floral', 'Medium', 'Light', 27.00, 47.00, 23.00, 'Passionfruit, red berry, bright', 'https://images.unsplash.com/photo-1562059390-a761a084768e?auto=format&fit=crop&w=875&q=80&lot=82'),
('BN-183', 'Peru Soft Honey', 'Peru', 'Stress Relief & Smooth', 'Low', 'Medium', 22.00, 54.00, 28.00, 'Clover honey, soft nut, easy', 'https://images.unsplash.com/photo-1564890369478-c89ca6d9cde9?auto=format&fit=crop&w=880&q=80&lot=83'),
('BN-184', 'Costa Rica Decaf Night', 'Costa Rica', 'Decaf & Wellness', 'Decaf', 'Dark', 25.00, 61.00, 33.00, 'Dark cocoa, roasted almond, restful', 'https://images.unsplash.com/photo-1565452344518-47faca79dc69?auto=format&fit=crop&w=885&q=80&lot=84'),
('BN-185', 'Yemen Chocolate Fig', 'Yemen', 'Nutty & Chocolatey', 'Medium', 'Medium', 36.00, 23.00, 8.00, 'Sweet fig, dark chocolate, rich', 'https://images.unsplash.com/photo-1567880905822-56f8e06fe630?auto=format&fit=crop&w=890&q=80&lot=85'),
('BN-186', 'India High Voltage', 'India', 'Strong & High Caffeine', 'High', 'Dark', 20.00, 30.00, 13.00, 'Bold spice, dark roast, strong kick', 'https://images.unsplash.com/photo-1570968915860-54d5c301fa9f?auto=format&fit=crop&w=895&q=80&lot=86'),
('BN-187', 'Kenya Rosehip & Plum', 'Kenya', 'Fruity & Floral', 'High', 'Light', 29.00, 37.00, 18.00, 'Sweet plum, rosehip, juicy', 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?auto=format&fit=crop&w=900&q=80&lot=87'),
('BN-188', 'Papua New Guinea Calm', 'Papua New Guinea', 'Stress Relief & Smooth', 'Low', 'Medium', 25.00, 44.00, 23.00, 'Sweet cream, mild fruit, balanced', 'https://images.unsplash.com/photo-1574914629385-46448b767aec?auto=format&fit=crop&w=905&q=80&lot=88'),
('BN-189', 'Honduras Decaf Caramel', 'Honduras', 'Decaf & Wellness', 'Decaf', 'Medium', 22.00, 51.00, 28.00, 'Creamy caramel, soft cocoa', 'https://images.unsplash.com/photo-1576092768241-dec231879fc3?auto=format&fit=crop&w=910&q=80&lot=89'),
('BN-190', 'El Salvador Almond Joy', 'El Salvador', 'Nutty & Chocolatey', 'Medium', 'Medium', 24.00, 58.00, 33.00, 'Sweet almond, coconut, chocolate', 'https://images.unsplash.com/photo-1578314675249-a6910f80cc4e?auto=format&fit=crop&w=915&q=80&lot=90'),
('BN-191', 'Brazil Power Crema', 'Brazil', 'Strong & High Caffeine', 'High', 'Espresso', 23.00, 20.00, 8.00, 'Thick crema, dark hazelnut, punchy', 'https://images.unsplash.com/photo-1579954115545-a95591f28bfc?auto=format&fit=crop&w=920&q=80&lot=91'),
('BN-192', 'Rwanda Sweet Nectar', 'Rwanda', 'Fruity & Floral', 'Medium', 'Light', 27.00, 27.00, 13.00, 'Nectarine, honey, floral finish', 'https://images.unsplash.com/photo-1580933073521-dc49ac0d4e6a?auto=format&fit=crop&w=925&q=80&lot=92'),
('BN-193', 'Bali Gentle Morning', 'Indonesia', 'Stress Relief & Smooth', 'Low', 'Medium', 26.00, 34.00, 18.00, 'Vanilla sugar, soft spice, smooth', 'https://images.unsplash.com/photo-1582213782179-e0d53f98f2ca?auto=format&fit=crop&w=930&q=80&lot=93'),
('BN-194', 'Nicaragua Decaf Velvet', 'Nicaragua', 'Decaf & Wellness', 'Decaf', 'Medium', 23.00, 41.00, 23.00, 'Velvety cocoa, brown butter', 'https://images.unsplash.com/photo-1585238342024-78d387f4a707?auto=format&fit=crop&w=935&q=80&lot=94'),
('BN-195', 'Costa Rica Cocoa Roast', 'Costa Rica', 'Nutty & Chocolatey', 'Medium', 'Dark', 24.00, 48.00, 28.00, 'Rich cocoa, roasted walnut', 'https://images.unsplash.com/photo-1587734195503-904fca47e0e9?auto=format&fit=crop&w=940&q=80&lot=95'),
('BN-196', 'Guatemala Espresso Gold', 'Guatemala', 'Strong & High Caffeine', 'High', 'Espresso', 27.00, 55.00, 33.00, 'Dark cherry, bittersweet cocoa', 'https://images.unsplash.com/photo-1592663527359-cf6642f54cff?auto=format&fit=crop&w=945&q=80&lot=96'),
('BN-197', 'Ethiopia Peach Blossom', 'Ethiopia', 'Fruity & Floral', 'Medium', 'Light', 28.00, 62.00, 8.00, 'Ripe peach, orange blossom, sweet', 'https://images.unsplash.com/photo-1594631252845-29fc4cc8cde9?auto=format&fit=crop&w=950&q=80&lot=97'),
('BN-198', 'Jamaica Smooth Island', 'Jamaica', 'Stress Relief & Smooth', 'Low', 'Medium', 40.00, 24.00, 13.00, 'Sweet cream, mild nut, zero bitterness', 'https://images.unsplash.com/photo-1596078841242-12f73dc697c6?auto=format&fit=crop&w=955&q=80&lot=98'),
('BN-199', 'Kenya Decaf Citrus', 'Kenya', 'Decaf & Wellness', 'Decaf', 'Light', 27.00, 31.00, 18.00, 'Sweet tangerine, honey, refreshing', 'https://images.unsplash.com/photo-1599639957043-f3aa5c986398?auto=format&fit=crop&w=960&q=80&lot=99'),
('BN-200', 'Colombia Classic Roast', 'Colombia', 'Nutty & Chocolatey', 'Medium', 'Medium', 23.00, 38.00, 23.00, 'Balanced chocolate, toasted almond, smooth', 'https://images.unsplash.com/photo-1602526430780-782d6b1783fa?auto=format&fit=crop&w=965&q=80&lot=100');

-- Seed Sample Orders & Items
INSERT INTO orders (order_id, customer_id, total_amount) VALUES
('ORD-901', 'CUST-101', 44.50),
('ORD-902', 'CUST-102', 42.50);

INSERT INTO order_items (order_id, bean_id, qty_kg, caffeine_pref, allergy_note, line_total) VALUES
('ORD-901', 'BN-102', 2.00, 'Extra High Boost', 'None', 38.00),
('ORD-902', 'BN-103', 1.50, 'Gentle / Reduced', 'No nut cross-contact', 36.00);

-- Seed Stock Proposals (Demonstrates Analyst -> Store Manager -> Vendor Workflow)
INSERT INTO stock_proposals (req_id, name, origin, category, caffeine, roast, price, stock_kg, submitted_by, analyst_approved, manager_approved, sent_to_vendor, admin_approved, published) VALUES
('REQ-201', 'Ethiopia Sunny Berry', 'Ethiopia', 'Fruity & Floral', 'Medium', 'Light', 26.00, 25.00, 'Bean Analyst', TRUE, FALSE, FALSE, FALSE, FALSE),
('REQ-202', 'Philippines Dark Roast', 'Philippines', 'Strong & High Caffeine', 'High', 'Dark', 21.00, 30.00, 'Store Manager (Aleena)', FALSE, FALSE, FALSE, FALSE, FALSE);

-- Seed Vendor Shipments
INSERT INTO vendor_shipments (shipment_id, req_id, vendor_name, bean_name, qty_kg, eta, status) VALUES
('SHP-501', NULL, 'Vendor', 'Ethiopia Floral Gold', 15.00, 'Nov 22, 2026', 'In Transit'),
('SHP-502', NULL, 'Vendor', 'Vietnam Strong Boost', 20.00, 'Nov 25, 2026', 'Scheduled');

-- Seed Direct Messages
INSERT INTO direct_messages (thread_key, sender_id, sender_name, message_text) VALUES
('ADM-001__MGR-001', 'MGR-001', 'Store Manager (Aleena)', 'Waiting for Bean Analyst approval on REQ-202 before sending to Vendor.'),
('ADM-001__ANL-001', 'ANL-001', 'Bean Analyst', 'Approved REQ-201 (Ethiopia Sunny Berry) — ready for Store Manager dispatch.'),
('ADM-001__VND-001', 'VND-001', 'Vendor', 'Shipment SHP-501 (15 kg) is sealed and departing on schedule.'),
('ADM-001__CUST-101', 'CUST-101', 'Ibtesaam', 'Hi! Please note no nut cross-contact on my next order.');

-- Seed Activity Logs
INSERT INTO activity_logs (act_id, act_type, act_text, act_time) VALUES
('ACT-1', 'ORDER', 'Order ORD-901 placed by Ibtesaam (2 kg Vietnam Strong Boost).', '10 mins ago'),
('ACT-2', 'INVENTORY', 'Request REQ-201 (Ethiopia Sunny Berry) passed Step 1 Analyst approval.', '35 mins ago'),
('ACT-3', 'USER', 'Active workspace initialized with 100 coffee bean lots.', '1 hour ago'),
('ACT-4', 'MESSAGE', 'Direct channel ready with Store Manager, Bean Analyst & Vendors.', 'Just now');