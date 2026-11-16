const crypto = require('crypto');
const fs = require('fs');

const ENTITY_NAME = 'ROBDOE';
const ENTITY_DOMAIN = 'robdoe-inc-charity.com.au';
const WORKSPACE_DIR = 'C:\\robdoe-Inc-Charity';
const LEDGER_DIR = `${WORKSPACE_DIR}\\Matrix-Ledger`;
const JURY_LOG = `${LEDGER_DIR}\\MATRIX_JURY_LOGS.json`;
const COM_PORT = '\\\\.\\COM6';

if (!fs.existsSync(LEDGER_DIR)) fs.mkdirSync(LEDGER_DIR, { recursive: true });

// 7-Chakra Color Mapping Array (Ansi 256-Bit Spectrum)
const CHAKRAS = [
  { name: "Crown",     color: "198", ring: "Top_Left" },    // Violet
  { name: "Third Eye", color: "39",  ring: "Top_Right" },    // Indigo
  { name: "Throat",    color: "51",  ring: "Mid_Left" },    // Light Blue
  { name: "Heart",     color: "82",  ring: "Mid_Center" },  // Green
  { name: "Solar P.",  color: "226", ring: "Mid_Right" },   // Yellow
  { name: "Sacral",    color: "208", ring: "Bot_Left" },    // Orange
  { name: "Root",      color: "196", ring: "Bot_Right" }    // Red
];

const SOLAR_DAY_SECS = 86400;
const ARC_FRACTION = 7200;

console.clear();

setInterval(() => {
  const timestamp = new Date().toISOString();
  
  let matrixHash = '';
  let assetCount = 0;
  try {
    const files = fs.readdirSync(WORKSPACE_DIR, { withFileTypes: true })
      .filter(dirent => dirent.isFile() && !dirent.name.includes('Matrix-Ledger') && !dirent.name.includes('SovereignLedgerLogs'));
    assetCount = files.length;
    const hashStream = crypto.createHash('sha256');
    for (const file of files) {
      const content = fs.readFileSync(`${WORKSPACE_DIR}\\${file.name}`);
      hashStream.update(content);
    }
    matrixHash = hashStream.digest('hex');
  } catch (e) {
    matrixHash = crypto.createHash('sha256').update(Math.random().toString()).digest('hex');
  }

  const elapsedCycles = (Date.now() % (SOLAR_DAY_SECS * 1000)) / 1000;
  const currentArcStep = Math.floor(elapsedCycles * (ARC_FRACTION / SOLAR_DAY_SECS)) % ARC_FRACTION;
  const degreePhase = ((currentArcStep / ARC_FRACTION) * 360).toFixed(2);

  let comStatus = "ONLINE";
  try {
    const pulsePayload = JSON.stringify({ entity: ENTITY_NAME, timestamp, step: currentArcStep, hash: matrixHash.substring(0, 16) }) + "\n";
    fs.writeFileSync(COM_PORT, pulsePayload, 'utf8');
  } catch (err) {
    comStatus = "STANDBY/OFFLINE";
  }

  console.clear();
  console.log("\x1b[38;5;82m%s\x1b[0m", "=====================================================================");
  console.log("\x1b[38;5;226m%s\x1b[0m", "     ROBDOE SOVEREIGN GEOMETRY MATRIX ENGINE [ENTITY: ROBDOE]        ");
  console.log("\x1b[38;5;82m%s\x1b[0m", "=====================================================================");
  console.log(` \x1b[33m[ENTITY / DOMAIN]\x1b[0m : ${ENTITY_NAME} (${ENTITY_DOMAIN})`);
  console.log(` \x1b[33m[WORKSPACE]\x1b[0m      : C:\\robdoe-Inc-Charity (${assetCount} assets locked)`);
  console.log(` \x1b[33m[CLOCK_HARMONIC]\x1b[0m : ${currentArcStep}/${ARC_FRACTION} Arcs      | \x1b[33m[SOLAR_BASE]\x1b[0m: ${SOLAR_DAY_SECS}s`);
  console.log(` \x1b[33m[TRUTH_ENGINE]\x1b[0m   : ATL v5.0-CHAKRA   | \x1b[36m[SIG]\x1b[0m: robdoeVmark:${matrixHash.substring(0,8)}`);
  console.log(` \x1b[33m[COM6_HARDWARE]\x1b[0m  : 115200 Baud       | \x1b[35m[STATUS]\x1b[0m: ${comStatus}`);
  console.log("\x1b[38;5;82m%s\x1b[0m", "=====================================================================");
  
  console.log("\x1b[37m [HEXAGONAL CHAKRA VECTOR NODES]:\x1b[0m");
  console.log(`    (O)--> [\x1b[38;5;${CHAKRAS[0].color}m${CHAKRAS[0].name}\x1b[0m]        (O)--> [\x1b[38;5;${CHAKRAS[1].color}m${CHAKRAS[1].name}\x1b[0m]        <- [2 TOP RINGS]`);
  console.log(` (O)--> [\x1b[38;5;${CHAKRAS[2].color}m${CHAKRAS[2].name}\x1b[0m]    (O)--> [\x1b[38;5;${CHAKRAS[3].color}m${CHAKRAS[3].name}\x1b[0m]    (O)--> [\x1b[38;5;${CHAKRAS[4].color}m${CHAKRAS[4].name}\x1b[0m]    <- [3 MIDDLE RINGS]`);
  console.log(`    (O)--> [\x1b[38;5;${CHAKRAS[5].color}m${CHAKRAS[5].name}\x1b[0m]        (O)--> [\x1b[38;5;${CHAKRAS[6].color}m${CHAKRAS[6].name}\x1b[0m]        <- [2 BOTTOM RINGS]`);
  
  console.log("\x1b[38;5;82m%s\x1b[0m", "---------------------------------------------------------------------");
  console.log("\x1b[35m [DYNAMIC NESTED LOCK STATE]:\x1b[0m");
  console.log(`    ⊙   [4-Circle Outer Shield Cluster] : LOCKED IN PERFECT FREQUENCY AT 1/${ARC_FRACTION}`);
  console.log(`    ▲   [3-Circle Inner Core Trinity]   : PHASE POSITION AT ${degreePhase}° DEGREES`);
  console.log("\x1b[38;5;82m%s\x1b[0m", "=====================================================================");
  console.log("\x1b[31m%s\x1b[0m", " [ROBDOE COCKPIT STREAM ACTIVE - PRESS CTRL+C TO INTERRUPT]");

  const telemetryLine = { entity: ENTITY_NAME, domain: ENTITY_DOMAIN, timestamp, lock_step: currentArcStep, phase_deg: degreePhase, asset_count: assetCount, com_status: comStatus, hash: `robdoeVmark:${matrixHash}` };
  fs.appendFileSync(JURY_LOG, JSON.stringify(telemetryLine) + "\n", 'utf8');
}, 1000);
