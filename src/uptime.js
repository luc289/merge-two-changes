'use strict';

// Durée de fonctionnement du processus, en secondes entières.
function uptimeSeconds() {
  return Math.floor(process.uptime());
}

module.exports = { uptimeSeconds };
