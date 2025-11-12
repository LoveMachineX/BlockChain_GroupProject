// scripts/deploy.js
const { ethers } = require("hardhat");

async function main() {
  const [deployer] = await ethers.getSigners();
  
  console.log("Deploying TAB Protocol with account:", deployer.address);
  console.log("Account balance:", ethers.utils.formatEther(await deployer.getBalance()));

  // 部署配置
  const deploymentConfig = {
    tokenName: "Real World Asset Token",
    tokenSymbol: "RWA", 
    collateralRatio: 4000, // 40%
  };

  try {
    // 部署工厂合约
    console.log("Deploying TABFactory...");
    const TABFactory = await ethers.getContractFactory("TABFactory");
    const factory = await TABFactory.deploy();
    await factory.deployed();
    console.log("TABFactory deployed to:", factory.address);

    // 部署完整协议
    console.log("Deploying full protocol...");
    const tx = await factory.deployProtocol(
      deploymentConfig.tokenName,
      deploymentConfig.tokenSymbol,
      deploymentConfig.collateralRatio
    );
    
    const receipt = await tx.wait();
    
    // 从事件中获取部署的合约地址
    const protocolEvent = receipt.events.find(e => e.event === 'ProtocolDeployed');
    
    if (!protocolEvent) {
      throw new Error("ProtocolDeployed event not found");
    }

    const deploymentInfo = {
      network: (await ethers.provider.getNetwork()).name,
      deployer: deployer.address,
      factory: factory.address,
      registry: protocolEvent.args.registry,
      oracleData: protocolEvent.args.oracleData,
      assetToken: protocolEvent.args.assetToken,
      config: deploymentConfig,
      timestamp: new Date().toISOString(),
      blockNumber: receipt.blockNumber,
      transactionHash: receipt.transactionHash
    };

    // 在 Remix 中直接输出部署信息（不使用文件系统）
    console.log("=== 🎉 DEPLOYMENT SUCCESSFUL ===");
    console.log("TABFactory:", deploymentInfo.factory);
    console.log("TABRegistry:", deploymentInfo.registry);
    console.log("OracleData:", deploymentInfo.oracleData);
    console.log("AssetToken:", deploymentInfo.assetToken);
    console.log("Deployer:", deploymentInfo.deployer);
    console.log("Network:", deploymentInfo.network);
    console.log("Block Number:", deploymentInfo.blockNumber);
    console.log("Transaction Hash:", deploymentInfo.transactionHash);
    console.log("Timestamp:", deploymentInfo.timestamp);
    console.log("=== DEPLOYMENT COMPLETE ===");

    // 返回部署信息供后续使用
    return deploymentInfo;

  } catch (error) {
    console.error("❌ Deployment failed:", error);
    throw error;
  }
}

// 在 Remix 环境中执行
main()
  .then(() => process.exit(0))
  .catch((error) => {
    console.error(error);
    process.exit(1);
  });