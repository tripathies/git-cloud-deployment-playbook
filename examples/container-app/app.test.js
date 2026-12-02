const assert = require("node:assert/strict");
const test = require("node:test");
const { createServer } = require("./app");

test("health endpoint returns healthy", async () => {
  const server = createServer();
  await new Promise((resolve) => server.listen(0, "127.0.0.1", resolve));
  const address = server.address();

  try {
    const response = await fetch("http://127.0.0.1:" + address.port + "/healthz");
    assert.equal(response.status, 200);
    assert.deepEqual(await response.json(), { status: "healthy" });
  } finally {
    await new Promise((resolve, reject) => {
      server.close((error) => error ? reject(error) : resolve());
    });
  }
});
