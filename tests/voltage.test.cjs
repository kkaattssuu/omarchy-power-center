const assert = require("node:assert/strict");
const { batteryVoltagePath } = require("../Model.js");

const display = { isPresent: true, nativePath: "" };
const pack = { isPresent: true, isLaptopBattery: true, nativePath: "BAT1" };
const peripheral = { isPresent: true, isLaptopBattery: false, nativePath: "mouse" };
const fullPath = "/sys/devices/platform/power_supply/BAT1";

assert.equal(batteryVoltagePath({ ...display, nativePath: fullPath }, []), `${fullPath}/voltage_now`);
assert.equal(batteryVoltagePath(display, [pack, peripheral]), "/sys/class/power_supply/BAT1/voltage_now");
assert.equal(batteryVoltagePath(display, [{ ...pack, nativePath: fullPath }]), `${fullPath}/voltage_now`);
assert.equal(batteryVoltagePath(display, [peripheral, { ...pack, isPresent: false }]), "");
assert.equal(batteryVoltagePath(display, [pack, { ...pack, nativePath: "BAT0" }]), "");
assert.equal(batteryVoltagePath(display, [{ ...pack, nativePath: "" }]), "");
assert.equal(batteryVoltagePath(null, [pack]), "");
