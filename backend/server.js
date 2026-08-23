const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const sqlite3 = require('sqlite3').verbose();
const path = require('path');
const midtransClient = require('midtrans-client');

const app = express();
const PORT = 3001;

// Midtrans Snap Configuration (Sandbox Mode)
const snap = new midtransClient.Snap({
    isProduction: false,
    serverKey: process.env.MIDTRANS_SERVER_KEY || 'SB-Mid-server-YOUR_SANDBOX_SERVER_KEY',
    clientKey: process.env.MIDTRANS_CLIENT_KEY || 'SB-Mid-client-YOUR_SANDBOX_CLIENT_KEY'
});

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
        // Users Table
        db.run(`CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            email TEXT UNIQUE NOT NULL,
            password TEXT NOT NULL,
            points INTEGER DEFAULT 0,
            createdAt DATETIME DEFAULT CURRENT_TIMESTAMP
        )`);

        // Outlets Table
        db.run(`CREATE TABLE IF NOT EXISTS outlets (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            address TEXT NOT NULL,
            distance REAL NOT NULL,
            status TEXT DEFAULT 'Buka',
            openHours TEXT DEFAULT '07:00 - 22:00'
        )`);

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

        // Addresses Table
        db.run(`CREATE TABLE IF NOT EXISTS addresses (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER,
            label TEXT DEFAULT 'Rumah',
            recipientName TEXT NOT NULL,
            phone TEXT NOT NULL,
            fullAddress TEXT NOT NULL,
            benchmarkNote TEXT,
            cityDistrict TEXT NOT NULL,
            postalCode TEXT,
            isPrimary INTEGER DEFAULT 0,
            createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (userId) REFERENCES users (id)
        )`);

        // Orders Table
        db.run(`CREATE TABLE IF NOT EXISTS orders (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            userId INTEGER,
            items TEXT NOT NULL,
            total INTEGER NOT NULL,
            orderType TEXT DEFAULT 'Dine In',
            paymentMethod TEXT DEFAULT 'QRIS',
            status TEXT DEFAULT 'Pending',
            snapToken TEXT,
            snapRedirectUrl TEXT,
            paymentStatus TEXT DEFAULT 'pending',
            createdAt DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (userId) REFERENCES users (id)
        )`, (err) => {
            if (!err) {
                // Ensure columns exist if database was already created
                db.run(`ALTER TABLE orders ADD COLUMN userId INTEGER`, () => {});
                db.run(`ALTER TABLE orders ADD COLUMN orderType TEXT DEFAULT 'Dine In'`, () => {});
                db.run(`ALTER TABLE orders ADD COLUMN paymentMethod TEXT DEFAULT 'QRIS'`, () => {});
                db.run(`ALTER TABLE orders ADD COLUMN snapToken TEXT`, () => {});
                db.run(`ALTER TABLE orders ADD COLUMN snapRedirectUrl TEXT`, () => {});
                db.run(`ALTER TABLE orders ADD COLUMN paymentStatus TEXT DEFAULT 'pending'`, () => {});
                seedData();
            }
        });
    });
}

function seedData() {
    // Seed Outlets
    db.get("SELECT count(*) as count FROM outlets", (err, row) => {
        if (!err && row.count === 0) {
            console.log("Seeding outlets...");
            const outlets = [
                { name: 'Outlet Bendungan Hilir', address: 'Jl. Bendungan Hilir No. 10, Jakarta Pusat', distance: 0.8, status: 'Buka', openHours: '07:00 - 22:00' },
                { name: 'Outlet HOS Cokroaminoto', address: 'Jl. HOS Cokroaminoto No. 45, Menteng', distance: 1.5, status: 'Buka', openHours: '07:00 - 22:00' },
                { name: 'Outlet Senopati', address: 'Jl. Senopati No. 88, Kebayoran Baru', distance: 3.2, status: 'Buka', openHours: '08:00 - 23:00' },
                { name: 'Outlet Gatot Subroto', address: 'Plaza Gatot Subroto Lt. 1, Jakarta Selatan', distance: 4.1, status: 'Buka', openHours: '07:30 - 21:30' }
            ];

            const insertOutlet = db.prepare(`INSERT INTO outlets (name, address, distance, status, openHours) VALUES (?, ?, ?, ?, ?)`);
            outlets.forEach(o => {
                insertOutlet.run(o.name, o.address, o.distance, o.status, o.openHours);
            });
            insertOutlet.finalize();
        }
    });

    // Seed Products
    db.get("SELECT count(*) as count FROM products", (err, row) => {
        if (err) return console.error(err.message);
        if (row.count === 0) {
            console.log("Seeding initial coffee products...");

            const categories = ['Favorit Semua Orang', 'Machiato', 'Latte', 'Americano', 'Non-Coffee', 'Pastry & Bakery'];
            categories.forEach(cat => {
                db.run(`INSERT INTO categories (name) VALUES (?)`, [cat]);
            });

            const products = [
                {
                    name: 'Caffe Mocha',
                    description: 'Perpaduan sempurna antara espresso kaya rasa, susu hangat, dan cokelat murni berkualitas tinggi.',
                    price: 35000,
                    rating: 4.8,
                    reviews: 230,
                    image: 'https://images.unsplash.com/photo-1541167760496-1628856ab772?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice/Hot',
                    categoryId: 3
                },
                {
                    name: 'Flat White',
                    description: 'Espresso ganda dengan microfoam susu yang sangat lembut dan kental.',
                    price: 35000,
                    rating: 4.8,
                    reviews: 120,
                    image: 'https://images.unsplash.com/photo-1572442388796-11668a67e53d?q=80&w=1000&auto=format&fit=crop',
                    type: 'Hot',
                    categoryId: 3
                },
                {
                    name: 'Caramel Macchiato',
                    description: 'Susu vanila yang lembut ditambahkan espresso dan saus karamel lezat di atasnya.',
                    price: 38000,
                    rating: 4.9,
                    reviews: 310,
                    image: 'https://images.unsplash.com/photo-1485808191679-5f86510681a2?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice/Hot',
                    categoryId: 2
                },
                {
                    name: 'Caffe Panna',
                    description: 'Espresso shot ganda pilihan yang disajikan dengan krim manis segar di atasnya.',
                    price: 33000,
                    rating: 4.7,
                    reviews: 90,
                    image: 'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?q=80&w=1000&auto=format&fit=crop',
                    type: 'Hot',
                    categoryId: 2
                },
                {
                    name: 'Iced Americano',
                    description: 'Espresso murni diekstrak sempurna yang dicampur dengan air dingin dan es segar.',
                    price: 28000,
                    rating: 4.7,
                    reviews: 185,
                    image: 'https://images.unsplash.com/photo-1517701604599-bb29b565090c?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice',
                    categoryId: 4
                },
                {
                    name: 'Hazelnut Latte',
                    description: 'Espresso dengan sirup hazelnut harum manis dan racikan susu hangat spesial.',
                    price: 37000,
                    rating: 4.8,
                    reviews: 142,
                    image: 'https://images.unsplash.com/photo-1534778101976-62847782c213?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice/Hot',
                    categoryId: 3
                },
                {
                    name: 'Matcha Green Tea Latte',
                    description: 'Matcha Jepang premium berpadu harmonis dengan susu segar manis gurih.',
                    price: 36000,
                    rating: 4.8,
                    reviews: 198,
                    image: 'https://images.unsplash.com/photo-1536256263959-770b48d82b0a?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice/Hot',
                    categoryId: 5
                },
                {
                    name: 'Avocado Coffee Espresso',
                    description: 'Jus alpukat kental segar yang disiram dengan espresso pahit gurih spesial.',
                    price: 40000,
                    rating: 4.9,
                    reviews: 412,
                    image: 'https://images.unsplash.com/photo-1551024709-8f23befc6f87?q=80&w=1000&auto=format&fit=crop',
                    type: 'Ice Signature',
                    categoryId: 1
                },
                {
                    name: 'French Butter Croissant',
                    description: 'Pastry mentega renyah gurih luar, sangat lembut dan beraroma manis di dalam.',
                    price: 22000,
                    rating: 4.9,
                    reviews: 150,
                    image: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=1000&auto=format&fit=crop',
                    type: 'Fresh Baked',
                    categoryId: 6
                },
                {
                    name: 'Classic Cheese Donut',
                    description: 'Donut empuk klasik bertekstur lembut dengan taburan keju manis melimpah.',
                    price: 18000,
                    rating: 4.9,
                    reviews: 210,
                    image: 'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?q=80&w=1000&auto=format&fit=crop',
                    type: 'Fresh Baked',
                    categoryId: 6
                },
                {
                    name: 'Almond Cinnamon Danish',
                    description: 'Pastry khas Eropa tabur kayu manis harum dan kenari almond renyah garing.',
                    price: 25000,
                    rating: 4.8,
                    reviews: 118,
                    image: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?q=80&w=1000&auto=format&fit=crop',
                    type: 'Fresh Baked',
                    categoryId: 6
                },
                {
                    name: 'Double Choco Muffin',
                    description: 'Muffin lezat cokelat Belgia kaya rasa dengan lelehan cokelat di setiap gigitan.',
                    price: 20000,
                    rating: 4.7,
                    reviews: 95,
                    image: 'https://images.unsplash.com/photo-1607958996333-41aef7caefaa?q=80&w=1000&auto=format&fit=crop',
                    type: 'Fresh Baked',
                    categoryId: 6
                }
            ];

            const insert = db.prepare(`INSERT INTO products (name, description, price, rating, reviews, image, type, categoryId) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`);
            products.forEach(p => {
                insert.run(p.name, p.description, p.price, p.rating, p.reviews, p.image, p.type, p.categoryId);
            });
            insert.finalize();
        } else {
            // Update category 1 name to 'Favorit Semua Orang'
            db.run("UPDATE categories SET name = 'Favorit Semua Orang' WHERE id = 1 OR name = 'All Coffee'");

            // Ensure Pastry category exists even if products table was seeded earlier
            db.get("SELECT count(*) as count FROM categories WHERE name = ?", ['Pastry & Bakery'], (e, r) => {
                if (!e && r.count === 0) {
                    db.run(`INSERT INTO categories (name) VALUES (?)`, ['Pastry & Bakery'], function() {
                        const pastryCatId = this.lastID || 6;
                        const pastryProducts = [
                            { name: 'French Butter Croissant', description: 'Pastry mentega renyah gurih luar, sangat lembut dan beraroma manis di dalam.', price: 22000, rating: 4.9, reviews: 150, image: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=1000&auto=format&fit=crop', type: 'Fresh Baked', categoryId: pastryCatId },
                            { name: 'Classic Cheese Donut', description: 'Donut empuk klasik bertekstur lembut dengan taburan keju manis melimpah.', price: 18000, rating: 4.9, reviews: 210, image: 'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?q=80&w=1000&auto=format&fit=crop', type: 'Fresh Baked', categoryId: pastryCatId },
                            { name: 'Almond Cinnamon Danish', description: 'Pastry khas Eropa tabur kayu manis harum dan kenari almond renyah garing.', price: 25000, rating: 4.8, reviews: 118, image: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?q=80&w=1000&auto=format&fit=crop', type: 'Fresh Baked', categoryId: pastryCatId },
                            { name: 'Double Choco Muffin', description: 'Muffin lezat cokelat Belgia kaya rasa dengan lelehan cokelat di setiap gigitan.', price: 20000, rating: 4.7, reviews: 95, image: 'https://images.unsplash.com/photo-1607958996333-41aef7caefaa?q=80&w=1000&auto=format&fit=crop', type: 'Fresh Baked', categoryId: pastryCatId }
                        ];
                        const ins = db.prepare(`INSERT INTO products (name, description, price, rating, reviews, image, type, categoryId) VALUES (?, ?, ?, ?, ?, ?, ?, ?)`);
                        pastryProducts.forEach(p => ins.run(p.name, p.description, p.price, p.rating, p.reviews, p.image, p.type, p.categoryId));
                        ins.finalize();
                    });
                }
            });
        }
    });

    // Seed Demo User
    db.get("SELECT count(*) as count FROM users", (err, row) => {
        if (!err && row.count === 0) {
            db.run(`INSERT INTO users (name, email, password, points) VALUES (?, ?, ?, ?)`,
                ['Pelanggan Setia', 'user@kopi.com', '123456', 50]
            );
        }
    });

    // Seed Demo Addresses
    db.get("SELECT count(*) as count FROM addresses", (err, row) => {
        if (!err && row.count === 0) {
            console.log("Seeding demo addresses...");
            const insertAddr = db.prepare(`INSERT INTO addresses (userId, label, recipientName, phone, fullAddress, benchmarkNote, cityDistrict, postalCode, isPrimary) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`);
            insertAddr.run(1, 'Rumah', 'Pelanggan Setia', '0812-9876-5432', 'Jl. Sudirman No. 123, RT 02/RW 05', 'Pagar Hitam, Samping Alfamart', 'Jakarta Pusat, Tanah Abang', '10210', 1);
            insertAddr.run(1, 'Kantor', 'Pelanggan Setia (Kantor)', '0812-9876-5432', 'Menara BCA Lt. 25, Jl. M.H. Thamrin No. 1', 'Lobi Utama, Masuk via Lift Utara', 'Jakarta Pusat, Menteng', '10310', 0);
            insertAddr.finalize();
        }
    });
}

// API Endpoints

// GET Outlets
app.get('/api/outlets', (req, res) => {
    db.all("SELECT * FROM outlets ORDER BY distance ASC", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ data: rows });
    });
});

// GET AI Recommendations for Pastry Pairing based on Product
app.get('/api/recommendations', (req, res) => {
    const { productId } = req.query;

    db.get("SELECT * FROM products WHERE id = ?", [productId || 1], (err, product) => {
        if (err || !product) {
            // Fallback pairing
            return res.json({
                data: [
                    { id: 101, name: 'French Butter Croissant', price: 22000, matchScore: 98, image: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=600&auto=format&fit=crop', description: 'Pastry mentega renyah luar lembut dalam' },
                    { id: 102, name: 'Almond Cinnamon Danish', price: 25000, matchScore: 95, image: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?q=80&w=600&auto=format&fit=crop', description: 'Pastry tabur kayu manis & kenari almond' }
                ]
            });
        }

        let recommendations = [];
        const productName = (product.name || '').toLowerCase();

        if (productName.includes('americano') || productName.includes('panna')) {
            recommendations = [
                { id: 103, name: 'Classic Cheese Donut', price: 18000, matchScore: 99, image: 'https://images.unsplash.com/photo-1527515637462-cff94eecc1ac?q=80&w=600&auto=format&fit=crop', description: 'Donut empuk dengan taburan keju melimpah' },
                { id: 101, name: 'French Butter Croissant', price: 22000, matchScore: 96, image: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=600&auto=format&fit=crop', description: 'Pastry mentega renyah luar lembut dalam' }
            ];
        } else if (productName.includes('mocha') || productName.includes('caramel')) {
            recommendations = [
                { id: 102, name: 'Almond Cinnamon Danish', price: 25000, matchScore: 98, image: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?q=80&w=600&auto=format&fit=crop', description: 'Pastry tabur kayu manis & kenari almond' },
                { id: 104, name: 'Double Choco Muffin', price: 20000, matchScore: 94, image: 'https://images.unsplash.com/photo-1607958996333-41aef7caefaa?q=80&w=600&auto=format&fit=crop', description: 'Muffin lezat cokelat Belgia kaya rasa' }
            ];
        } else {
            recommendations = [
                { id: 101, name: 'French Butter Croissant', price: 22000, matchScore: 98, image: 'https://images.unsplash.com/photo-1555507036-ab1f4038808a?q=80&w=600&auto=format&fit=crop', description: 'Pastry mentega renyah luar lembut dalam' },
                { id: 102, name: 'Almond Cinnamon Danish', price: 25000, matchScore: 95, image: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?q=80&w=600&auto=format&fit=crop', description: 'Pastry tabur kayu manis & kenari almond' }
            ];
        }

        res.json({ data: recommendations, pairedWith: product.name });
    });
});

// GET Real-time Order Tracking Status
app.get('/api/orders/:id/status', (req, res) => {
    const { id } = req.params;

    db.get("SELECT * FROM orders WHERE id = ?", [id], (err, order) => {
        if (err || !order) return res.status(404).json({ error: "Pesanan tidak ditemukan." });

        const createdAt = new Date(order.createdAt).getTime();
        const now = new Date().getTime();
        const elapsedSec = Math.floor((now - createdAt) / 1000);

        const isTakeAway = (order.orderType === 'Take Away' || order.orderType === 'Pengiriman Online');

        if (isTakeAway) {
            let step = 1;
            let stepName = 'Pesanan Diterima';
            let stepDesc = 'Barista menerima rincian pesanan dan menyiapkan bahan espresso.';
            let estimatedMinutes = 20;
            let progress = 0.15;

            if (elapsedSec > 15 && elapsedSec <= 35) {
                step = 2;
                stepName = 'Sedang Diseduh Barista';
                stepDesc = 'Minuman & pastry pesanan Anda sedang disiapkan secara higienis.';
                estimatedMinutes = 15;
                progress = 0.35;
            } else if (elapsedSec > 35 && elapsedSec <= 60) {
                step = 3;
                stepName = 'Driver Mengambil Pesanan';
                stepDesc = 'Kurir Kopi Satu Cangkir telah tiba di outlet & mengambil pesanan.';
                estimatedMinutes = 10;
                progress = 0.60;
            } else if (elapsedSec > 60 && elapsedSec <= 90) {
                step = 4;
                stepName = 'Kurir Dalam Perjalanan';
                stepDesc = 'Kurir sedang membawa kopi hangat Anda langsung ke lokasi tujuan.';
                estimatedMinutes = 4;
                progress = 0.85;
            } else if (elapsedSec > 90) {
                step = 5;
                stepName = 'Pesanan Tiba & Diterima';
                stepDesc = 'Pesanan telah sampai di lokasi Anda. Selamat menikmati!';
                estimatedMinutes = 0;
                progress = 1.0;
            }

            return res.json({
                data: {
                    orderId: order.id,
                    orderType: order.orderType,
                    isDelivery: true,
                    currentStep: step,
                    totalSteps: 5,
                    stepName: stepName,
                    stepDesc: stepDesc,
                    estimatedMinutes: estimatedMinutes,
                    progress: progress,
                    paymentMethod: order.paymentMethod,
                    total: order.total,
                    baristaName: 'Barista Budi & Team',
                    outletName: 'Outlet Bendungan Hilir',
                    courierInfo: {
                        name: 'Budi Santoso',
                        role: 'Kurir Spesialis Kopi',
                        phone: '0812-3456-7890',
                        vehicle: 'Honda Vario 160 Hitam',
                        plateNumber: 'B 4891 SAK',
                        rating: 4.9,
                        avatar: 'https://images.unsplash.com/photo-1534528741775-53994a69daeb?q=80&w=300&auto=format&fit=crop'
                    },
                    createdAt: order.createdAt
                }
            });
        }

        // Standard Dine In logic
        let step = 1;
        let stepName = 'Pesanan Diterima';
        let stepDesc = 'Barista telah menerima pesanan Anda dan menyiapkan cangkir.';
        let estimatedMinutes = 10;

        if (elapsedSec > 15 && elapsedSec <= 45) {
            step = 2;
            stepName = 'Sedang Diseduh Barista';
            stepDesc = 'Espresso sedang diekstrak & susu segar di-steam dengan teliti.';
            estimatedMinutes = 4;
        } else if (elapsedSec > 45) {
            step = 3;
            stepName = 'Siap Diambil di Konter';
            stepDesc = 'Pesanan Anda sudah selesai diseduh! Silakan ambil di meja barista.';
            estimatedMinutes = 0;
        }

        res.json({
            data: {
                orderId: order.id,
                orderType: order.orderType,
                isDelivery: false,
                currentStep: step,
                totalSteps: 3,
                stepName: stepName,
                stepDesc: stepDesc,
                estimatedMinutes: estimatedMinutes,
                paymentMethod: order.paymentMethod,
                total: order.total,
                baristaName: 'Barista Budi & Team',
                outletName: 'Outlet Bendungan Hilir',
                createdAt: order.createdAt
            }
        });
    });
});

// ADDRESS ENDPOINTS

// GET Addresses by UserId
app.get('/api/addresses/:userId', (req, res) => {
    const { userId } = req.params;
    db.all("SELECT * FROM addresses WHERE userId = ? ORDER BY isPrimary DESC, id DESC", [userId], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ data: rows });
    });
});

// POST New Address
app.post('/api/addresses', (req, res) => {
    const { userId, label, recipientName, phone, fullAddress, benchmarkNote, cityDistrict, postalCode, isPrimary } = req.body;

    if (!recipientName || !phone || !fullAddress || !cityDistrict) {
        return res.status(400).json({ error: "Nama penerima, no. telp, alamat lengkap, dan kota wajib diisi." });
    }

    const uid = userId ? parseInt(userId) : 1;
    const primary = isPrimary ? 1 : 0;

    if (primary === 1) {
        db.run("UPDATE addresses SET isPrimary = 0 WHERE userId = ?", [uid]);
    }

    db.run(
        `INSERT INTO addresses (userId, label, recipientName, phone, fullAddress, benchmarkNote, cityDistrict, postalCode, isPrimary) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)`,
        [uid, label || 'Rumah', recipientName, phone, fullAddress, benchmarkNote || '', cityDistrict, postalCode || '', primary],
        function (err) {
            if (err) return res.status(500).json({ error: err.message });
            db.get("SELECT * FROM addresses WHERE id = ?", [this.lastID], (e, row) => {
                if (e) return res.status(500).json({ error: e.message });
                res.json({ message: "Alamat berhasil ditambahkan", data: row });
            });
        }
    );
});

// PUT Update Address
app.put('/api/addresses/:id', (req, res) => {
    const { id } = req.params;
    const { userId, label, recipientName, phone, fullAddress, benchmarkNote, cityDistrict, postalCode, isPrimary } = req.body;

    const uid = userId ? parseInt(userId) : 1;
    const primary = isPrimary ? 1 : 0;

    if (primary === 1) {
        db.run("UPDATE addresses SET isPrimary = 0 WHERE userId = ?", [uid]);
    }

    db.run(
        `UPDATE addresses SET label = ?, recipientName = ?, phone = ?, fullAddress = ?, benchmarkNote = ?, cityDistrict = ?, postalCode = ?, isPrimary = ? WHERE id = ?`,
        [label || 'Rumah', recipientName, phone, fullAddress, benchmarkNote || '', cityDistrict, postalCode || '', primary, id],
        function (err) {
            if (err) return res.status(500).json({ error: err.message });
            db.get("SELECT * FROM addresses WHERE id = ?", [id], (e, row) => {
                if (e) return res.status(500).json({ error: e.message });
                res.json({ message: "Alamat berhasil diperbarui", data: row });
            });
        }
    );
});

// DELETE Address
app.delete('/api/addresses/:id', (req, res) => {
    const { id } = req.params;
    db.run("DELETE FROM addresses WHERE id = ?", [id], function (err) {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ message: "Alamat berhasil dihapus", id: parseInt(id) });
    });
});

// PUT Set Primary Address
app.put('/api/addresses/:id/primary', (req, res) => {
    const { id } = req.params;
    const { userId } = req.body;
    const uid = userId ? parseInt(userId) : 1;

    db.run("UPDATE addresses SET isPrimary = 0 WHERE userId = ?", [uid], (err) => {
        if (err) return res.status(500).json({ error: err.message });
        db.run("UPDATE addresses SET isPrimary = 1 WHERE id = ?", [id], (err2) => {
            if (err2) return res.status(500).json({ error: err2.message });
            res.json({ message: "Alamat utama berhasil diubah", primaryId: parseInt(id) });
        });
    });
});

// AUTH Endpoints
app.post('/api/auth/register', (req, res) => {
    const { name, email, password } = req.body;
    if (!name || !email || !password) {
        return res.status(400).json({ error: "Nama, email, dan password wajib diisi." });
    }

    db.run(`INSERT INTO users (name, email, password, points) VALUES (?, ?, ?, 10)`,
        [name, email, password],
        function (err) {
            if (err) {
                if (err.message.includes('UNIQUE')) {
                    return res.status(400).json({ error: "Email sudah terdaftar. Silakan login." });
                }
                return res.status(500).json({ error: err.message });
            }

            db.get("SELECT id, name, email, points, createdAt FROM users WHERE id = ?", [this.lastID], (e, row) => {
                if (e) return res.status(500).json({ error: e.message });
                res.json({
                    message: "Registrasi berhasil! Selamat datang di Kopi Satu Cangkir.",
                    user: row
                });
            });
        }
    );
});

app.post('/api/auth/login', (req, res) => {
    const { email, password } = req.body;
    if (!email || !password) {
        return res.status(400).json({ error: "Email dan password wajib diisi." });
    }

    db.get("SELECT id, name, email, points, createdAt FROM users WHERE email = ? AND password = ?",
        [email, password],
        (err, row) => {
            if (err) return res.status(500).json({ error: err.message });
            if (!row) return res.status(401).json({ error: "Email atau password salah." });

            res.json({
                message: "Login berhasil!",
                user: row
            });
        }
    );
});

app.get('/api/users/:id', (req, res) => {
    const { id } = req.params;
    db.get("SELECT id, name, email, points, createdAt FROM users WHERE id = ?", [id], (err, row) => {
        if (err) return res.status(500).json({ error: err.message });
        if (!row) return res.status(404).json({ error: "User tidak ditemukan." });
        res.json({ data: row });
    });
});

// GET Categories
app.get('/api/categories', (req, res) => {
    db.all("SELECT * FROM categories", [], (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ data: rows });
    });
});

// GET Products
app.get('/api/products', (req, res) => {
    const { categoryId, search } = req.query;
    let query = "SELECT * FROM products WHERE 1=1";
    let params = [];

    if (categoryId && categoryId !== '1') {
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

// POST Order with Midtrans Snap Payment Integration
app.post('/api/orders', async (req, res) => {
    const { userId, items, total, orderType, paymentMethod } = req.body;
    const itemsStr = typeof items === 'string' ? items : JSON.stringify(items);
    const type = orderType || 'Dine In';
    const payment = paymentMethod || 'QRIS';
    const uid = userId ? parseInt(userId) : null;

    db.run(`INSERT INTO orders (userId, items, total, orderType, paymentMethod, status, paymentStatus) VALUES (?, ?, ?, ?, ?, 'Pending', 'pending')`,
        [uid, itemsStr, total, type, payment],
        async function (err) {
            if (err) return res.status(500).json({ error: err.message });

            const orderId = this.lastID;
            const earnedPoints = Math.floor(total / 10000);

            if (uid && earnedPoints > 0) {
                db.run(`UPDATE users SET points = points + ? WHERE id = ?`, [earnedPoints, uid]);
            }

            // Create Midtrans Transaction
            const midtransOrderId = `KOPI-${orderId}-${Date.now()}`;
            const parsedItems = Array.isArray(items) ? items : (typeof items === 'string' ? JSON.parse(items) : []);

            const itemDetails = parsedItems.map((item, idx) => ({
                id: item.id ? String(item.id) : `item-${idx + 1}`,
                price: parseInt(item.price || item.totalPrice || total),
                quantity: parseInt(item.quantity || item.qty || 1),
                name: (item.name || 'Produk Kopi').substring(0, 50)
            }));

            const parameter = {
                transaction_details: {
                    order_id: midtransOrderId,
                    gross_amount: total
                },
                credit_card: {
                    secure: true
                },
                customer_details: {
                    first_name: "Pelanggan",
                    last_name: "Kopi Satu Cangkir",
                    email: "pelanggan@kopi.com"
                }
            };

            if (itemDetails.length > 0) {
                parameter.item_details = itemDetails;
            }

            let snapToken = null;
            let snapRedirectUrl = null;

            try {
                const transaction = await snap.createTransaction(parameter);
                snapToken = transaction.token;
                snapRedirectUrl = transaction.redirect_url;
            } catch (snapErr) {
                console.warn("Midtrans Snap Notice:", snapErr.message);
                // Fallback simulation URL if Sandbox Key is invalid / placeholder
                snapToken = `DEMO-SNAP-TOKEN-${orderId}`;
                snapRedirectUrl = `https://app.sandbox.midtrans.com/snap/v2/vtweb/${midtransOrderId}`;
            }

            // Save Midtrans Snap tokens in Database
            db.run(`UPDATE orders SET snapToken = ?, snapRedirectUrl = ? WHERE id = ?`, [snapToken, snapRedirectUrl, orderId]);

            res.json({
                message: "Pesanan berhasil dibuat. Silakan selesaikan pembayaran Midtrans.",
                orderId: orderId,
                status: "Pending",
                paymentStatus: "pending",
                snapToken: snapToken,
                snapRedirectUrl: snapRedirectUrl,
                earnedPoints: earnedPoints,
                createdAt: new Date().toISOString()
            });
        }
    );
});

// Webhook / Notification Endpoint from Midtrans
app.post('/api/payment/notification', async (req, res) => {
    try {
        const notification = req.body;
        let orderId = notification.order_id;
        let transactionStatus = notification.transaction_status;
        let fraudStatus = notification.fraud_status;

        try {
            const statusResponse = await snap.transaction.notification(notification);
            orderId = statusResponse.order_id;
            transactionStatus = statusResponse.transaction_status;
            fraudStatus = statusResponse.fraud_status;
        } catch (err) {
            console.warn("Notification verify fallback:", err.message);
        }

        console.log(`Notification received for Order ID: ${orderId}, Status: ${transactionStatus}`);

        let paymentStatus = 'pending';
        let orderStatus = 'Pending';

        if (transactionStatus == 'capture') {
            if (fraudStatus == 'challenge') {
                paymentStatus = 'challenge';
            } else if (fraudStatus == 'accept') {
                paymentStatus = 'settlement';
                orderStatus = 'Sedang Diseduh Barista';
            }
        } else if (transactionStatus == 'settlement') {
            paymentStatus = 'settlement';
            orderStatus = 'Sedang Diseduh Barista';
        } else if (transactionStatus == 'cancel' || transactionStatus == 'deny' || transactionStatus == 'expire') {
            paymentStatus = 'failed';
            orderStatus = 'Dibatalkan';
        } else if (transactionStatus == 'pending') {
            paymentStatus = 'pending';
        }

        // Extract original numeric DB order id from 'KOPI-{id}-{timestamp}'
        const parts = orderId ? orderId.split('-') : [];
        const dbOrderId = parts.length >= 2 ? parts[1] : orderId;

        if (dbOrderId) {
            db.run(`UPDATE orders SET paymentStatus = ?, status = ? WHERE id = ?`, [paymentStatus, orderStatus, dbOrderId]);
        }

        res.status(200).json({ status: 'OK' });
    } catch (err) {
        console.error('Error handling Midtrans notification:', err.message);
        res.status(500).json({ error: err.message });
    }
});

// GET Orders
app.get('/api/orders', (req, res) => {
    const { userId } = req.query;
    let query = "SELECT * FROM orders";
    let params = [];

    if (userId) {
        query += " WHERE userId = ?";
        params.push(userId);
    }
    query += " ORDER BY createdAt DESC";

    db.all(query, params, (err, rows) => {
        if (err) return res.status(500).json({ error: err.message });
        res.json({ data: rows });
    });
});

app.listen(PORT, () => {
    console.log(`Server running on http://localhost:${PORT}`);
});
