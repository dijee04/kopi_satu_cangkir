const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const app = express();
const PORT = 3001;

// Middleware
app.use(cors());
app.use(bodyParser.json());

// Database Setup
const dbPath = path.resolve(__dirname, 'database.sqlite');
const db = new sqlite3.Database(dbPath, (err) => {
    if (err) {
        console.error('Error opening database:', err.message);
    } else {
        console.log('Connected to SQLite database.');
        initDb();
    }
});

function initDb() {
    db.serialize(() => {
        // Categories Table
        db.run(`CREATE TABLE IF NOT EXISTS categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
        )`);

        // Products Table
        db.run(`CREATE TABLE IF NOT EXISTS products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT,
            price INTEGER NOT NULL,
            rating REAL,
            reviews INTEGER,
            image TEXT,
            type TEXT,
            categoryId INTEGER,
            FOREIGN KEY (categoryId) REFERENCES categories (id)
        )`);

        // Orders Table
        db.run(`CREATE TABLE IF NOT EXISTS orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            items TEXT NOT NULL,
            total INTEGER NOT NULL,
            orderType TEXT DEFAULT 'Dine In',
            paymentMethod TEXT DEFAULT 'QRIS',
            status TEXT DEFAULT 'Pending',
            createdAt DATETIME DEFAULT CURRENT_TIMESTAMP
        )`, (err) => {
            if (!err) {
                seedData();
            }
        });
    });
}

function seedData() {
    db.get("SELECT count(*) as count FROM products", (err, row) => {
        if (err) return console.error(err.message);
        if (row.count === 0) {
            console.log("Seeding initial coffee products...");

            // Categories
            const categories = ['All Coffee', 'Machiato', 'Latte', 'Americano', 'Non-Coffee'];
            categories.forEach(cat => {
                db.run(`INSERT INTO categories (name) VALUES (?)`, [cat]);
            });

            // Products
            const products = [
                {
                    name: 'Caffe Mocha',
                    description: 'Perpaduan sempurna antara espresso kaya rasa, susu hangat, dan cokelat murni berkualtias tinggi.',
                    price: 35000,
                    rating: 4.8,
                    reviews: 230,
                    image: 'https://images.unsplash.com/photo-1541167760496-1628856ab772?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice/Hot',
                    categoryId: 3 // Latte
                },
                {
                    name: 'Flat White',
                    description: 'Espresso ganda dengan microfoam susu yang sangat lembut dan kental.',
                    price: 35000,
                    rating: 4.8,
                    reviews: 120,
                    image: 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?q=80&w=1000&auto=format&fit=crop',
                    type: 'Hot',
                    categoryId: 3 // Latte
                },
                {
                    name: 'Caramel Macchiato',
                    description: 'Susu vanila yang lembut ditambahkan espresso dan saus karamel lezat di atasnya.',
                    price: 38000,
                    rating: 4.9,
                    reviews: 310,
                    image: 'https://images.unsplash.com/photo-1485808191679-5f86510681a2?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice/Hot',
                    categoryId: 2 // Machiato
                },
                {
                    name: 'Caffe Panna',
                    description: 'Espresso shot ganda pilihan yang disajikan dengan krim manis segar di atasnya.',
                    price: 33000,
                    rating: 4.7,
                    reviews: 90,
                    image: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?q=80&w=1000&auto=format&fit=crop',
                    type: 'Hot',
                    categoryId: 2 // Machiato
                },
                {
                    name: 'Iced Americano',
                    description: 'Espresso murni diekstrak sempurna yang dicampur dengan air dingin dan es segar.',
                    price: 28000,
                    rating: 4.7,
                    reviews: 185,
                    image: 'https://images.unsplash.com/photo-1517701604599-bb29b565090c?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice',
                    categoryId: 4 // Americano
                },
                {
                    name: 'Hazelnut Latte',
                    description: 'Espresso dengan sirup hazelnut harum manis dan racikan susu hangat spesial.',
                    price: 37000,
                    rating: 4.8,
                    reviews: 142,
                    image: 'https://images.unsplash.com/photo-1534778101976-62847782c213?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice/Hot',
                    categoryId: 3 // Latte
                },
                {
                    name: 'Matcha Green Tea Latte',
                    description: 'Matcha Jepang premium berpadu harmonis dengan susu segar manis gurih.',
                    price: 36000,
                    rating: 4.8,
                    reviews: 198,
                    image: 'https://images.unsplash.com/photo-1536256263959-770b48d82b0a?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice/Hot',
                    categoryId: 5 // Non-Coffee
                },
                {
                    name: 'Avocado Coffee Espresso',
                    description: 'Jus alpukat kental segar yang disiram dengan espresso pahit gurih spesial.',
                    price: 40000,
                    rating: 4.9,
                    reviews: 412,
                    image: 'https://images.unsplash.com/photo-1551024709-8f23befc6f87?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice Signature',
                    categoryId: 1 // All / Signature
                }
            ];

            const insert = db.prepare(`INSERT INTO products (name, description, price, rating, reviews, image, type, categoryId) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`);
            products.forEach(p => {
                insert.run(p.name, p.description, p.price, p.rating, p.reviews, p.image, p.type, p.categoryId);
            });
            insert.finalize();
            console.log("Seed data created successfully.");
        }
    });
}

// API Endpoints

// GET Categories
app.get('/api/categories', (req, res) => {
    db.all("SELECT * FROM categories", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ data: rows });
    });
});

// GET Products (with categoryId and search filter support)
app.get('/api/products', (req, res) => {
    const { categoryId, search } = req.query;
    let query = "SELECT * FROM products WHERE 1=1";
    let params = [];

    if (categoryId && categoryId !== '1') { // 1 is 'All Coffee'
        query += " AND categoryId = ?";
        params.push(categoryId);
    }

    if (search && search.trim() !== '') {
        query += " AND (name LIKE ? OR description LIKE ? OR type LIKE ?)";
        const searchPattern = `%${search.trim()}%`;
        params.push(searchPattern, searchPattern, searchPattern);
    }

    db.all(query, params, (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ data: rows });
    });
});

// GET Product Detail
app.get('/api/products/:id', (req, res) => {
    const { id } = req.params;
    db.get("SELECT * FROM products WHERE id = ?", [id], (err, row) => {
        if (err) return res.status(500).json({ error: err.message });
        if (!row) return res.status(404).json({ error: "Product not found" });
        res.json({ data: row });
    });
});

// POST Order
app.post('/api/orders', (req, res) => {
    const { items, total, orderType, paymentMethod } = req.body;
    const itemsStr = typeof items === 'string' ? items : JSON.stringify(items);
    const type = orderType || 'Dine In';
    const payment = paymentMethod || 'QRIS';

    db.run(`INSERT INTO orders (items, total, orderType, paymentMethod, status) VALUES (?, ?, ?, ?, 'Pending')`,
        [itemsStr, total, type, payment],
        function (err) {
            if (err) return res.status(500).json({ error: err.message });
            res.json({
                message: "Order placed successfully",
                orderId: this.lastID,
                status: "Pending",
                createdAt: new Date().toISOString()
            });
        }
    );
});

// GET Orders
app.get('/api/orders', (req, res) => {
    db.all("SELECT * FROM orders ORDER BY createdAt DESC", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ data: rows });
    });
});

app.listen(PORT, () => {
    console.log(`Server running on http://localhost:${PORT}`);
});
