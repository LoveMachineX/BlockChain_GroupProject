// test/TABProtocol.test.js
const { expect } = require("chai");
const { ethers } = require("hardhat");

describe("TAB Protocol - 0.8.30 Version", function () {
  let tabRegistry, assetToken, oracleData, tabFactory;
  let owner, oracle, user1, user2;

  beforeEach(async function () {
    [owner, oracle, user1, user2] = await ethers.getSigners();

    // 部署工厂合约
    const TABFactory = await ethers.getContractFactory("TABFactory");
    tabFactory = await TABFactory.deploy();
    await tabFactory.deployed();

    // 通过工厂部署完整协议
    const tx = await tabFactory.deployProtocol(
      "Real World Asset",
      "RWA",
      4000 // 40% collateral ratio
    );
    
    const receipt = await tx.wait();
    
    // 从事件中获取部署的合约地址
    const event = receipt.events.find(e => e.event === 'ProtocolDeployed');
    const registryAddress = event.args.registry;
    const oracleAddress = event.args.oracleData;
    const tokenAddress = event.args.assetToken;

    // 获取合约实例
    tabRegistry = await ethers.getContractAt("TABRegistry", registryAddress);
    oracleData = await ethers.getContractAt("OracleData", oracleAddress);
    assetToken = await ethers.getContractAt("AssetToken", tokenAddress);
  });

  describe("Protocol Deployment", function () {
    it("应该正确部署所有合约", async function () {
      expect(await tabRegistry.oracleData()).to.equal(oracleData.address);
      expect(await assetToken.registry()).to.equal(tabRegistry.address);
      expect(await assetToken.collateralRatio()).to.equal(4000);
    });

    it("应该设置正确的所有权", async function () {
      expect(await tabRegistry.owner()).to.equal(owner.address);
      expect(await oracleData.owner()).to.equal(owner.address);
      expect(await assetToken.owner()).to.equal(owner.address);
    });
  });

  describe("Asset Registration", function () {
    beforeEach(async function () {
      // 授权预言机
      await oracleData.addAuthorizedOracle(oracle.address);
    });

    it("应该成功注册资产", async function () {
      await expect(
        tabRegistry.registerAsset(
          user1.address,
          ethers.utils.parseEther("1000"),
          "QmTestMetadataHash123",
          assetToken.address,
          "0x"
        )
      ).to.emit(tabRegistry, "AssetRegistered");
    });

    it("应该拒绝未授权地址注册资产", async function () {
      await expect(
        tabRegistry.connect(user1).registerAsset(
          user1.address,
          ethers.utils.parseEther("1000"),
          "QmTestMetadataHash123",
          assetToken.address,
          "0x"
        )
      ).to.be.revertedWith("TAB: Unauthorized minter");
    });
  });

  describe("Token Minting and Redemption", function () {
    let assetId;

    beforeEach(async function () {
      await oracleData.addAuthorizedOracle(oracle.address);
      
      // 注册资产
      const tx = await tabRegistry.registerAsset(
        user1.address,
        ethers.utils.parseEther("1000"),
        "QmTestMetadataHash123",
        assetToken.address,
        "0x"
      );
      const receipt = await tx.wait();
      const event = receipt.events.find(e => e.event === 'AssetRegistered');
      assetId = event.args.assetId;

      // 更新资产状态
      await oracleData.connect(oracle).updateAssetData(
        assetId,
        ethers.utils.parseEther("1000"),
        true
      );
    });

    it("应该允许使用抵押品铸造通证", async function () {
      const mintAmount = ethers.utils.parseEther("400");
      
      await expect(
        assetToken.connect(user1).mintWithCollateral(assetId, mintAmount)
      ).to.emit(assetToken, 'TokensMinted');

      expect(await assetToken.balanceOf(user1.address)).to.equal(mintAmount);
    });

    it("应该拒绝超额抵押铸造", async function () {
      const excessAmount = ethers.utils.parseEther("500"); // 超过40%抵押率
      
      await expect(
        assetToken.connect(user1).mintWithCollateral(assetId, excessAmount)
      ).to.be.revertedWith("AssetToken: Exceeds collateral");
    });
  });
});