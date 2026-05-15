require("@nomicfoundation/hardhat-toolbox");

const { extendEnvironment } = require("hardhat/config");
const Web3 = require("web3");

// The test harness (test/utils/index.js) expects a global `web3` instance.
// hardhat-toolbox doesn't provide one, so bind web3 to the Hardhat network
// provider here. (Token.sol and the tests are left untouched.)
extendEnvironment((hre) => {
	global.web3 = new Web3(hre.network.provider);
});

/** @type {import("hardhat/config").HardhatUserConfig} */
const config = {
	solidity: {
		version: "0.7.0",
		settings: {
			optimizer: { enabled: true, runs: 200 },
		},
	},
	networks: {
		hardhat: {
			chainId: 5777,
			gas: 8000000,

			hardfork: "berlin",
			gasPrice: 0,
			accounts: {
				accountsBalance: "1000000000000000",
			},
		},
		test: {
			url: "http://127.0.0.1:8545",
			gas: 8000000,
			chainId: 5777,
		},
	},
	paths: {
		sources: "contracts",
		tests: "test",
		cache: "cache",
		artifacts: "artifacts",
	},
};

module.exports = config;


