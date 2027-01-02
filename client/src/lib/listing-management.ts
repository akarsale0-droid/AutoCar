import type { Car } from "@/data";

export type OwnedCarPatch = Partial<Omit<Car, "id" | "mine" | "status">>;

export function updateOwnedCar(cars: Car[], id: number, patch: OwnedCarPatch): {
  cars: Car[];
  updated: boolean;
} {
  let updated = false;
  const next = cars.map((car) => {
    if (car.id !== id || !car.mine) return car;
    updated = true;
    return { ...car, ...patch, id: car.id, mine: true, status: car.status };
  });
  return { cars: updated ? next : cars, updated };
}

export function deleteOwnedCar(cars: Car[], id: number): {
  cars: Car[];
  deleted: boolean;
} {
  const owned = cars.some((car) => car.id === id && car.mine);
  if (!owned) return { cars, deleted: false };
  return { cars: cars.filter((car) => car.id !== id), deleted: true };
}
