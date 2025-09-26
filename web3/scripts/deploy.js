const hre = require("hardhat");

async function main() {
  const [deployer] = await hre.ethers.getSigners();

  console.log("Deploying contracts with the account:", deployer.address);
  console.log(
    "Deploying contracts with the account:",
    (await deployer.getBalance()).toString()
  );

  // const network = await hre.ethers.provider.getNetwork();
  console.log("\nDeploying TOKENICO contract......");

  const TokenTCO = await hre.ethers.getContractFactory("TokenICO");
  const tokenICO = await TokenTCO.deploy();

  await tokenICO.deployed();

  console.log("\nDeployment Successfull!");
  console.log("--------------------------");
  console.log("\nNEXT_PUBLICK_TOKEN_ICO_ADDRESS:", tokenICO.address);
  console.log("\nNEXT_PUBLICK_OWNER_ADDRESS:", deployer.address);

  // TOKEN CONTRACT DEPLOY

  console.log("\nDeploying LINKTUM contract......");

  const LINKTUM = await hre.ethers.getContractFactory("LINKTUM");
  const linkTum = await LINKTUM.deploy();

  await linkTum.deployed();

  console.log("\nDeployment Successfull!");
  console.log("--------------------------");
  console.log("\nNEXT_PUBLICK_TOKEN_ICO_ADDRESS:", linkTum.address);
  console.log("\nNEXT_PUBLICK_OWNER_ADDRESS:", deployer.address);
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });



