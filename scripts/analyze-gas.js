// scripts/analyze-gas.js
const { ethers } = require("hardhat");

async function analyzeGasUsage() {
  const [owner] = await ethers.getSigners();
  
  // 部署并分析gas消耗
  const TABFactory = await ethers.getContractFactory("TABFactory");
  const factory = await TABFactory.deploy();
  await factory.deployed();

  console.log("=== Gas Usage Analysis ===");
  
  // 分析协议部署gas
  const tx = await factory.deployProtocol("Test Token", "TEST", 4000);
  const receipt = await tx.wait();
  
  console.log("Protocol deployment gas used:", receipt.gasUsed.toString());
  
  // 分析各个操作的gas成本
  const registry = await ethers.getContractAt("TABRegistry", await factory.getLatestRegistry());
  
  const assetTx = await registry.registerAsset(
    owner.address,
    ethers.utils.parseEther("1000"),
    "QmTestHash",
    await factory.getLatestAssetToken(),
    "0x"
  );
  const assetReceipt = await assetTx.wait();
  
  console.log("Asset registration gas used:", assetReceipt.gasUsed.toString());
}

analyzeGasUsage();