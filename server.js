const express = require("express");
const mysql = require("mysql2/promise");
const cors = require("cors");
const path = require("path");

const app = express();
app.use(cors());
app.use(express.json({ limit: "15mb" }));
app.use(express.static(__dirname));

const db = mysql.createPool({
    host: "localhost",
    user: "root",
    password: "12345", 
    database: "aromatique_roastery",
    waitForConnections: true,
    connectionLimit: 10
});

// Verify connection & auto-ensure columns exist
async function initDatabase() {
    const conn = await db.getConnection();
    console.log("MySQL Pool Connected!");
    conn.release();

    const [propCols] = await db.query("SHOW COLUMNS FROM stock_proposals");
    const propNames = propCols.map(c => c.Field);
    if (!propNames.includes("manager_approved")) {
        await db.query("ALTER TABLE stock_proposals ADD COLUMN manager_approved BOOLEAN DEFAULT FALSE");
    }
    if (!propNames.includes("sent_to_vendor")) {
        await db.query("ALTER TABLE stock_proposals ADD COLUMN sent_to_vendor BOOLEAN DEFAULT FALSE");
    }

    const [shpCols] = await db.query("SHOW COLUMNS FROM vendor_shipments");
    if (!shpCols.map(c => c.Field).includes("req_id")) {
        await db.query("ALTER TABLE vendor_shipments ADD COLUMN req_id VARCHAR(20) NULL");
    }
}
initDatabase().catch(err => console.error("MySQL Connection Error:", err.message));

app.get("/", (req, res) => {
    res.sendFile(path.join(__dirname, "index.html"));
});

// Health Check
app.get("/api/health", async (req, res) => {
    try {
        await db.query("SELECT 1");
        res.json({ status: "MySQL Connected Successfully!" });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// GET Full Live State from MySQL (SQL -> Frontend Sync)
app.get("/api/state", async (req, res) => {
    try {
        const [users] = await db.query(
            "SELECT user_id AS id, full_name AS name, role, email, password_hash AS password, specialty FROM users"
        );
        const [beans] = await db.query(
            "SELECT bean_id AS id, name, origin, category, caffeine, roast, price, stock, sold, notes, image_url AS image FROM coffee_bean_lots ORDER BY bean_id ASC"
        );
        const [orders] = await db.query("SELECT * FROM orders ORDER BY order_date DESC");
        const [orderItems] = await db.query("SELECT * FROM order_items");
        const [proposals] = await db.query(
            `SELECT req_id AS id, name, origin, category, caffeine, roast, price, stock_kg AS stockKg,
                    submitted_by AS submittedBy, analyst_approved AS analystApproved,
                    manager_approved AS managerApproved, sent_to_vendor AS sentToVendor,
                    admin_approved AS adminApproved, published
             FROM stock_proposals`
        );
        const [shipments] = await db.query(
            "SELECT shipment_id AS id, req_id AS reqId, vendor_name AS vendor, bean_name AS beanName, qty_kg AS qtyKg, eta, status FROM vendor_shipments"
        );
        const [activities] = await db.query(
            "SELECT act_id AS id, act_type AS type, act_text AS text, act_time AS time FROM activity_logs ORDER BY created_at DESC LIMIT 50"
        );
        const [msgs] = await db.query(
            "SELECT thread_key, sender_id AS sender, sender_name AS senderName, message_text AS text, DATE_FORMAT(sent_at, '%h:%i %p') AS time FROM direct_messages ORDER BY message_id ASC"
        );

        const threads = {};
        msgs.forEach(m => {
            if (!threads[m.thread_key]) threads[m.thread_key] = [];
            threads[m.thread_key].push({ sender: m.sender, senderName: m.senderName, text: m.text, time: m.time });
        });

        const formattedOrders = orders.map(o => {
            const cust = users.find(u => u.id === o.customer_id);
            return {
                id: o.order_id,
                customer: cust ? cust.name : o.customer_id,
                date: new Date(o.order_date).toLocaleDateString("en-US", { month: "short", day: "numeric", year: "numeric" }),
                total: Number(o.total_amount),
                items: orderItems.filter(i => i.order_id === o.order_id).map(i => {
                    const b = beans.find(x => x.id === i.bean_id);
                    return {
                        beanId: i.bean_id,
                        name: b ? b.name : i.bean_id,
                        qtyKg: Number(i.qty_kg),
                        caffeinePref: i.caffeine_pref,
                        allergyNote: i.allergy_note,
                        lineTotal: Number(i.line_total)
                    };
                })
            };
        });

        res.json({
            accounts: users.map(u => ({
                ...u,
                badge: u.role.replace("_", " ").toLowerCase().replace(/\b\w/g, c => c.toUpperCase())
            })),
            beans: beans.map((b, idx) => ({
                ...b,
                price: Number(b.price),
                stock: Number(b.stock),
                sold: Number(b.sold),
                incoming: idx % 3 === 0 ? 10 + (idx % 12) : 0
            })),
            orders: formattedOrders,
            proposals: proposals.map(p => ({
                ...p,
                price: Number(p.price),
                stockKg: Number(p.stockKg),
                analystApproved: Boolean(p.analystApproved),
                managerApproved: Boolean(p.managerApproved),
                sentToVendor: Boolean(p.sentToVendor),
                adminApproved: Boolean(p.adminApproved),
                published: Boolean(p.published),
                image: "https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=950&q=80"
            })),
            shipments: shipments.map(s => ({ ...s, qtyKg: Number(s.qtyKg) })),
            activities,
            threads
        });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Seed 100 Beans if DB is empty
app.post("/api/seed-beans", async (req, res) => {
    try {
        const { beans } = req.body;
        for (const b of beans) {
            await db.query(
                `INSERT IGNORE INTO coffee_bean_lots (bean_id, name, origin, category, caffeine, roast, price, stock, sold, notes, image_url)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)`,
                [b.id, b.name, b.origin, b.category, b.caffeine, b.roast, b.price, b.stock, b.sold || 0, b.notes, b.image]
            );
        }
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// CRUD: CREATE & UPDATE Bean Lot (Store Manager)
app.post("/api/beans", async (req, res) => {
    try {
        const b = req.body;
        await db.query(
            `INSERT INTO coffee_bean_lots (bean_id, name, origin, category, caffeine, roast, price, stock, sold, notes, image_url)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE
                name=VALUES(name),
                origin=VALUES(origin),
                category=VALUES(category),
                caffeine=VALUES(caffeine),
                roast=VALUES(roast),
                price=VALUES(price),
                stock=VALUES(stock),
                sold=VALUES(sold),
                notes=VALUES(notes)`,
            [
                b.id,
                b.name,
                b.origin || "Colombia",
                b.category || "Nutty & Chocolatey",
                b.caffeine || "Medium",
                b.roast || "Medium",
                b.price,
                b.stock,
                b.sold || 0,
                b.notes || "",
                b.image || "https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?auto=format&fit=crop&w=900&q=80"
            ]
        );
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// CRUD: DELETE Bean Lot (Store Manager)
app.delete("/api/beans/:id", async (req, res) => {
    const conn = await db.getConnection();
    try {
        await conn.beginTransaction();
        const { id } = req.params;
        await conn.query("DELETE FROM order_items WHERE bean_id = ?", [id]);
        await conn.query("DELETE FROM coffee_bean_lots WHERE bean_id = ?", [id]);
        await conn.commit();
        res.json({ success: true });
    } catch (err) {
        await conn.rollback();
        res.status(500).json({ error: err.message });
    } finally {
        conn.release();
    }
});

// Place Order & Deduct Stock
app.post("/api/orders", async (req, res) => {
    const conn = await db.getConnection();
    try {
        await conn.beginTransaction();
        const { id, customerId, total, items } = req.body;
        await conn.query("INSERT INTO orders (order_id, customer_id, total_amount) VALUES (?, ?, ?)", [id, customerId, total]);
        for (const it of items) {
            await conn.query(
                "INSERT INTO order_items (order_id, bean_id, qty_kg, caffeine_pref, allergy_note, line_total) VALUES (?, ?, ?, ?, ?, ?)",
                [id, it.beanId, it.qtyKg, it.caffeinePref, it.allergyNote, it.lineTotal]
            );
            await conn.query(
                "UPDATE coffee_bean_lots SET stock = GREATEST(0, stock - ?), sold = sold + ? WHERE bean_id = ?",
                [it.qtyKg, it.qtyKg, it.beanId]
            );
        }
        await conn.commit();
        res.json({ success: true });
    } catch (err) {
        await conn.rollback();
        res.status(500).json({ error: err.message });
    } finally {
        conn.release();
    }
});

// Stock Proposals (Bean Analyst -> Store Manager -> Vendor)
app.post("/api/proposals", async (req, res) => {
    try {
        const p = req.body;
        await db.query(
            `INSERT INTO stock_proposals
             (req_id, name, origin, category, caffeine, roast, price, stock_kg, submitted_by, analyst_approved, manager_approved, sent_to_vendor, admin_approved, published)
             VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE
                analyst_approved=VALUES(analyst_approved),
                manager_approved=VALUES(manager_approved),
                sent_to_vendor=VALUES(sent_to_vendor),
                admin_approved=VALUES(admin_approved),
                published=VALUES(published)`,
            [
                p.id,
                p.name,
                p.origin,
                p.category,
                p.caffeine,
                p.roast,
                p.price,
                p.stockKg,
                p.submittedBy,
                Boolean(p.analystApproved),
                Boolean(p.managerApproved),
                Boolean(p.sentToVendor),
                Boolean(p.adminApproved),
                Boolean(p.published)
            ]
        );
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Vendor Shipments
app.post("/api/shipments", async (req, res) => {
    try {
        const s = req.body;
        await db.query(
            `INSERT INTO vendor_shipments (shipment_id, req_id, vendor_name, bean_name, qty_kg, eta, status)
             VALUES (?, ?, ?, ?, ?, ?, ?)
             ON DUPLICATE KEY UPDATE status=VALUES(status), eta=VALUES(eta)`,
            [s.id, s.reqId || null, s.vendor, s.beanName, s.qtyKg, s.eta, s.status]
        );
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Create Team Member
app.post("/api/users", async (req, res) => {
    try {
        const u = req.body;
        await db.query(
            "INSERT IGNORE INTO users (user_id, full_name, role, email, password_hash, specialty) VALUES (?, ?, ?, ?, ?, ?)",
            [u.id, u.name, u.role, u.email, u.password || "staff123", u.specialty]
        );
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Direct Messages
app.post("/api/messages", async (req, res) => {
    try {
        const { threadKey, sender, senderName, text } = req.body;
        await db.query(
            "INSERT INTO direct_messages (thread_key, sender_id, sender_name, message_text) VALUES (?, ?, ?, ?)",
            [threadKey, sender, senderName, text]
        );
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

// Activity Logs
app.post("/api/activities", async (req, res) => {
    try {
        const { id, type, text, time } = req.body;
        await db.query(
            "INSERT IGNORE INTO activity_logs (act_id, act_type, act_text, act_time) VALUES (?, ?, ?, ?)",
            [id, type, text, time]
        );
        res.json({ success: true });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
});

app.listen(5000, () => console.log("Website & MySQL API running on http://localhost:5000"));