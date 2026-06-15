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
        console.error('Error opening database', err.message);
    } else {
        console.log('Connected to the SQLite database.');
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
            console.log("Seeding data...");

            // Categories
            const categories = ['All Coffee', 'Machiato', 'Latte', 'Americano'];
            categories.forEach(cat => {
                db.run(`INSERT INTO categories (name) VALUES (?)`, [cat]);
            });

            // Products
            const products = [
                {
                    name: 'Caffe Mocha',
                    description: 'A cappuccino is an approximately 150 ml (5 oz) beverage, with 25 ml of espresso coffee and 85ml of fresh milk.',
                    price: 35000,
                    rating: 4.8,
                    reviews: 230,
                    image: 'https://images.unsplash.com/photo-1541167760496-1628856ab772?q=80&w=1000&auto=format&fit=crop', // Replace with local asset in Flutter if needed
                    type: 'Cappuccino',
                    categoryId: 1
                },
                {
                    name: 'Flat White',
                    description: 'Rich espresso with microfoam.',
                    price: 35000,
                    rating: 4.8,
                    reviews: 120,
                    image: 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?q=80&w=1000&auto=format&fit=crop',
                    type: 'Latte',
                    categoryId: 3
                },
                {
                    name: 'Caffe Panna',
                    description: 'Espresso with cream.',
                    price: 35000,
                    rating: 4.8,
                    reviews: 90,
                    image: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?q=80&w=1000&auto=format&fit=crop',
                    type: 'Machiato',
                    categoryId: 2
                }
            ];

            const insert = db.prepare(`INSERT INTO products (name, description, price, rating, reviews, image, type, categoryId) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`);
            products.forEach(p => {
                insert.run(p.name, p.description, p.price, p.rating, p.reviews, p.image, p.type, p.categoryId);
            });
            insert.finalize();
            console.log("Data seeded.");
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

// GET Products
app.get('/api/products', (req, res) => {
    const { categoryId } = req.query;
    let query = "SELECT * FROM products";
    let params = [];

    if (categoryId && categoryId !== '1') { // Assuming 1 is 'All Coffee'
        query += " WHERE categoryId = ?";
        params.push(categoryId);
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
    const { items, total } = req.body;
    // items should be a JSON string of the cart content
    const itemsStr = typeof items === 'string' ? items : JSON.stringify(items);

    db.run(`INSERT INTO orders (items, total) VALUES (?, ?)`, [itemsStr, total], function (err) {
        if (err) return res.status(500).json({ error: err.message });
        res.json({
            message: "Order placed successfully",
            orderId: this.lastID,
            status: "Pending"
        });
    });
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
