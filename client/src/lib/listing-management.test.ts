import { describe, expect, it } from "vitest";
import { SEED_CARS } from "../data";
import { deleteOwnedCar, updateOwnedCar } from "./listing-management";

describe("owned listing management", () => {
  it("updates only an owned listing and preserves its id, owner flag, and status", () => {
    const before = SEED_CARS.find((car) => car.id === 1)!;
    const result = updateOwnedCar(SEED_CARS, before.id, {
      price: before.price + 500,
      desc: "تم تحديث الوصف",
    });

    expect(result.updated).toBe(true);
    expect(result.cars.find((car) => car.id === before.id)).toMatchObject({
      id: before.id,
      mine: true,
      status: before.status,
      price: before.price + 500,
      desc: "تم تحديث الوصف",
    });
  });

  it("does not update a listing that is not owned", () => {
    const result = updateOwnedCar(SEED_CARS, 2, { price: 1 });
    expect(result.updated).toBe(false);
    expect(result.cars).toBe(SEED_CARS);
  });

  it("deletes an owned listing but leaves every other listing intact", () => {
    const beforeCount = SEED_CARS.length;
    const result = deleteOwnedCar(SEED_CARS, 1);
    expect(result.deleted).toBe(true);
    expect(result.cars).toHaveLength(beforeCount - 1);
    expect(result.cars.some((car) => car.id === 1)).toBe(false);
    expect(result.cars.some((car) => car.id === 2)).toBe(true);
  });

  it("does not delete a listing that is not owned", () => {
    const result = deleteOwnedCar(SEED_CARS, 2);
    expect(result.deleted).toBe(false);
    expect(result.cars).toBe(SEED_CARS);
  });
});
