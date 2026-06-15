const request = require('supertest');
const app = require('./index');

describe('News API Tests', () => {
  test('GET /health - should return healthy status', async () => {
    const res = await request(app).get('/health');
    expect(res.statusCode).toBe(200);
    expect(res.body.status).toBe('healthy');
  });

  test('GET /api/articles - should return all articles', async () => {
    const res = await request(app).get('/api/articles');
    expect(res.statusCode).toBe(200);
    expect(res.body.success).toBe(true);
    expect(res.body.data.length).toBeGreaterThan(0);
  });

  test('GET /api/articles/:id - should return single article', async () => {
    const res = await request(app).get('/api/articles/1');
    expect(res.statusCode).toBe(200);
    expect(res.body.data.id).toBe(1);
  });

  test('GET /api/articles/:id - should return 404 for invalid id', async () => {
    const res = await request(app).get('/api/articles/999');
    expect(res.statusCode).toBe(404);
  });

  test('GET /api/categories - should return categories list', async () => {
    const res = await request(app).get('/api/categories');
    expect(res.statusCode).toBe(200);
    expect(res.body.data.length).toBeGreaterThan(0);
  });
});
