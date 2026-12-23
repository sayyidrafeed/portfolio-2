"use client";

import { useSyncExternalStore } from "react";

const subscribe = () => () => {};
const browserYear = () => new Date().getFullYear();

export function CopyrightYear({ buildYear }: { buildYear: number }) {
  return useSyncExternalStore(subscribe, browserYear, () => buildYear);
}
