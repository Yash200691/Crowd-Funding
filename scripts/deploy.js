const hre = require("hardhat");

async function main() {
  // Get the contract factory and deploy the contract.
  // Note: Contract name should match exactly what's in your .sol file
  const CrowdFund = await hre.ethers.getContractFactory("CrowdFund"); // Changed from "crowdFunding"
  const deployedContract = await CrowdFund.deploy();
  
  // Wait for the contract's deployment transaction to be confirmed
  // and for the address to become available.
  await deployedContract.waitForDeployment();
  
  console.log("CrowdFund deployed to:", await deployedContract.getAddress());
  
  // Optional: Verify the deployment by calling numberOfCampaigns
  try {
    const numberOfCampaigns = await deployedContract.numberOfCampaigns();
    console.log("Initial number of campaigns:", numberOfCampaigns.toString());
    console.log("Deployment successful!");
  } catch (error) {
    console.error("Error calling numberOfCampaigns:", error);
  }
}

main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });