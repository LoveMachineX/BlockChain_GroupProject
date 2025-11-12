// scripts/verify.js
const { run } = require("hardhat");

async function main() {
  const deployment = require("../deployments/latest.json");
  
  console.log("Verifying contracts on Etherscan...");

  // 验证工厂合约
  try {
    await run("verify:verify", {
      address: deployment.factory,
      constructorArguments: [],
    });
    console.log("TABFactory verified successfully");
  } catch (error) {
    console.log("TABFactory verification failed:", error.message);
  }

  // 验证其他合约需要等待更长时间
  console.log("Waiting for block propagation...");
  await new Promise(resolve => setTimeout(resolve, 30000));

  // 这里可以添加其他合约的验证逻辑
}

main();