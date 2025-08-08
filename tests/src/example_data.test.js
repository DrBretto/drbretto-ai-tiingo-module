// tests/src/example_data_test.js

describe("Data Validation Tests", () => {
  // Example: Test for expected data structure
  test("should validate data structure for user object", () => {
    const userData = {
      id: "123",
      name: "John Doe",
      email: "john.doe@example.com",
      age: 30,
    };

    expect(userData).toHaveProperty("id");
    expect(userData).toHaveProperty("name");
    expect(userData).toHaveProperty("email");
    expect(userData).toHaveProperty("age");
    expect(typeof userData.id).toBe("string");
    expect(typeof userData.name).toBe("string");
    expect(typeof userData.email).toBe("string");
    expect(typeof userData.age).toBe("number");
  });

  // Example: Test for data range or constraints
  test("should validate age is within a reasonable range", () => {
    const validAge = 25;
    const invalidAge = 150;

    expect(validAge).toBeGreaterThanOrEqual(0);
    expect(validAge).toBeLessThanOrEqual(120);

    expect(invalidAge).not.toBeLessThanOrEqual(120);
  });

  // Example: Test for data type consistency
  test("should ensure all elements in an array are numbers", () => {
    const numericArray = [1, 2, 3, 4, 5];
    const mixedArray = [1, "2", 3];

    expect(numericArray.every((item) => typeof item === "number")).toBe(true);
    expect(mixedArray.every((item) => typeof item === "number")).toBe(false);
  });
});
