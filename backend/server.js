const express = require('express');
const cors = require('cors');
require('dotenv').config();

const db = require('./db');

const app = express();
const port = process.env.PORT || 5000;

app.use(cors());
app.use(express.json());

app.get('/', (req, res) => {
  res.send('Business Management API is running.');
});

app.get('/api/products', (req, res) => {
  db.query('SELECT * FROM products ORDER BY product_id DESC', (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(results);
  });
});

app.post('/api/products', (req, res) => {
  const { product_name, category, price, stock_quantity } = req.body;

  const sql = `
    INSERT INTO products (product_name, category, price, stock_quantity)
    VALUES (?, ?, ?, ?)
  `;

  db.query(sql, [product_name, category, price, stock_quantity], (err, result) => {
    if (err) return res.status(500).json({ error: err.message });

    res.status(201).json({
      message: 'Product added successfully.',
      product_id: result.insertId,
    });
  });
});

app.get('/api/customers', (req, res) => {
  db.query('SELECT * FROM customers ORDER BY customer_id DESC', (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(results);
  });
});

app.post('/api/customers', (req, res) => {
  const { full_name, email, phone, address } = req.body;

  const sql = `
    INSERT INTO customers (full_name, email, phone, address)
    VALUES (?, ?, ?, ?)
  `;

  db.query(sql, [full_name, email, phone, address], (err, result) => {
    if (err) return res.status(500).json({ error: err.message });

    res.status(201).json({
      message: 'Customer added successfully.',
      customer_id: result.insertId,
    });
  });
});

app.get('/api/employees', (req, res) => {
  db.query('SELECT * FROM employees ORDER BY employee_id DESC', (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json(results);
  });
});

app.post('/api/employees', (req, res) => {
  const { full_name, email, phone, job_title, salary, hire_date } = req.body;

  const sql = `
    INSERT INTO employees (full_name, email, phone, job_title, salary, hire_date)
    VALUES (?, ?, ?, ?, ?, ?)
  `;

  db.query(
    sql,
    [full_name, email, phone, job_title, salary, hire_date],
    (err, result) => {
      if (err) return res.status(500).json({ error: err.message });

      res.status(201).json({
        message: 'Employee added successfully.',
        employee_id: result.insertId,
      });
    },
  );
});

app.get('/api/sales', (req, res) => {
  const sql = `
    SELECT
      s.sale_id,
      s.customer_id,
      s.employee_id,
      s.sale_date,
      s.total_amount,
      c.full_name AS customer_name,
      e.full_name AS employee_name,
      COALESCE(
        JSON_ARRAYAGG(
          JSON_OBJECT(
            'sale_item_id', si.sale_item_id,
            'sale_id', si.sale_id,
            'product_id', si.product_id,
            'product_name', p.product_name,
            'quantity', si.quantity,
            'unit_price', si.unit_price,
            'subtotal', si.subtotal
          )
        ),
        JSON_ARRAY()
      ) AS items
    FROM sales s
    LEFT JOIN customers c ON s.customer_id = c.customer_id
    LEFT JOIN employees e ON s.employee_id = e.employee_id
    LEFT JOIN sale_items si ON s.sale_id = si.sale_id
    LEFT JOIN products p ON si.product_id = p.product_id
    GROUP BY s.sale_id
    ORDER BY s.sale_id DESC
  `;

  db.query(sql, (err, results) => {
    if (err) return res.status(500).json({ error: err.message });

    const sales = results.map((sale) => {
      const items = typeof sale.items === 'string' ? JSON.parse(sale.items) : sale.items;

      return {
        ...sale,
        items: Array.isArray(items)
          ? items.filter((item) => item.sale_item_id !== null)
          : [],
      };
    });

    res.json(sales);
  });
});

app.post('/api/sales', (req, res) => {
  const { customer_id, employee_id, items } = req.body;

  if (!items || items.length === 0) {
    return res.status(400).json({ error: 'At least one sale item is required.' });
  }

  const totalAmount = items.reduce((sum, item) => {
    return sum + Number(item.quantity) * Number(item.unit_price);
  }, 0);

  db.beginTransaction((transactionErr) => {
    if (transactionErr) {
      return res.status(500).json({ error: transactionErr.message });
    }

    const saleSql = `
      INSERT INTO sales (customer_id, employee_id, total_amount)
      VALUES (?, ?, ?)
    `;

    db.query(saleSql, [customer_id, employee_id, totalAmount], (saleErr, saleResult) => {
      if (saleErr) {
        return db.rollback(() => res.status(500).json({ error: saleErr.message }));
      }

      const saleId = saleResult.insertId;
      const saleItems = items.map((item) => [
        saleId,
        item.product_id,
        item.quantity,
        item.unit_price,
        Number(item.quantity) * Number(item.unit_price),
      ]);

      const itemSql = `
        INSERT INTO sale_items
          (sale_id, product_id, quantity, unit_price, subtotal)
        VALUES ?
      `;

      db.query(itemSql, [saleItems], (itemErr) => {
        if (itemErr) {
          return db.rollback(() => res.status(500).json({ error: itemErr.message }));
        }

        db.commit((commitErr) => {
          if (commitErr) {
            return db.rollback(() => res.status(500).json({ error: commitErr.message }));
          }

          res.status(201).json({
            message: 'Sale added successfully.',
            sale_id: saleId,
          });
        });
      });
    });
  });
});

app.listen(port, () => {
  console.log(`Server running on http://localhost:${port}`);
});
