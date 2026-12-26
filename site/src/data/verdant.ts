// Demonstration figures, taken from the fresh seed of the 4D project
// (Project/Sources/Methods/VD_Seed.4dm). They are a snapshot for the website,
// not a live connection to the desktop application.

export const rooms = [
  { code: 'VR-01', name: 'Dock Room A', site: 'Hackney Wick', trays: 60, tempC: 20.4, humidity: 64, co2: 900 },
  { code: 'VR-02', name: 'Canopy Bay', site: 'Hackney Wick', trays: 48, tempC: 22.1, humidity: 71, co2: 1050 },
  { code: 'VR-03', name: 'Cold Chain Vault', site: 'Deptford', trays: 40, tempC: 15.8, humidity: 58, co2: 620 },
];

export const lifecycle = ['sown', 'germinating', 'growing', 'harvesting', 'closed'] as const;

export const batches = [
  { code: 'VB-2609-01', crop: 'Butterhead lettuce', room: 'VR-01', trays: 30, sownOn: '2026-09-01', cycleDays: 35, state: 'closed', gramsPerTray: 180 },
  { code: 'VB-2610-02', crop: 'Thai basil', room: 'VR-02', trays: 24, sownOn: '2026-10-15', cycleDays: 42, state: 'harvesting', gramsPerTray: 140 },
  { code: 'VB-2611-03', crop: 'Curly kale', room: 'VR-01', trays: 20, sownOn: '2026-11-05', cycleDays: 40, state: 'growing', gramsPerTray: 220 },
  { code: 'VB-2612-04', crop: 'Pea shoots', room: 'VR-03', trays: 12, sownOn: '2026-12-10', cycleDays: 18, state: 'sown', gramsPerTray: 260 },
];

export const lots = [
  { lot: 'VH-2026-0001', batch: 'VB-2609-01', crop: 'Butterhead lettuce', harvestedOn: '2026-10-14', gradeA: 4200, gradeB: 900, reject: 350, allocated: 4800, customers: 'Riverside Kitchens 3,000 g · Marsh Grocers 1,800 g' },
  { lot: 'VH-2026-0002', batch: 'VB-2610-02', crop: 'Thai basil', harvestedOn: '2026-12-20', gradeA: 1500, gradeB: 600, reject: 80, allocated: 0, customers: 'not yet allocated' },
];

const DAY = 86_400_000;
const isoDay = (ms: number) => new Date(ms).toISOString().slice(0, 10);

// Same arithmetic as VerdantForecast: expected = sown + cycle; grams = trays x yield per tray.
export const forecast = batches
  .filter((b) => b.state !== 'closed')
  .map((b) => {
    const expected = Date.parse(b.sownOn) + b.cycleDays * DAY;
    const weekday = new Date(expected).getUTCDay(); // 0 = Sunday
    const daysSinceMonday = (weekday + 6) % 7;
    return {
      code: b.code,
      crop: b.crop,
      expectedHarvest: isoDay(expected),
      week: isoDay(expected - daysSinceMonday * DAY),
      grams: b.trays * b.gramsPerTray,
    };
  });

export const forecastTotal = forecast.reduce((sum, f) => sum + f.grams, 0);
