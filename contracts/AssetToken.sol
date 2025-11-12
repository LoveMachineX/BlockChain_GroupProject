// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./TABRegistry.sol";

/**
 * @title AssetToken
 * @dev 资产映射通证合约 - 完整修复
 */
contract AssetToken is ERC20, ReentrancyGuard, Ownable {
    struct CollateralInfo {
        uint256 assetId;
        uint256 collateralValue;
        uint256 mintedAmount;
        uint256 liquidationThreshold;
        bool isActive;
    }

    TABRegistry public immutable registry;
    uint256 public collateralRatio;
    uint256 public constant RATIO_BASE = 10000;

    mapping(uint256 => CollateralInfo) public collateralRecords;
    mapping(address => uint256[]) public userCollaterals;

    event TokensMinted(
        uint256 indexed assetId,
        address indexed user,
        uint256 amount
    );

    event TokensRedeemed(
        uint256 indexed assetId,
        address indexed user,
        uint256 amount
    );

    event LiquidationTriggered(
        uint256 indexed assetId,
        address liquidator,
        uint256 liquidatedAmount
    );

    /**
     * @dev 构造函数 - 完整修复
     */
    constructor(
        string memory name,
        string memory symbol,
        address _registry,
        uint256 _collateralRatio,
        address initialOwner
    ) 
        ERC20(name, symbol)
        Ownable(initialOwner)
    {
        require(_registry != address(0), "AssetToken: Invalid registry");
        require(_collateralRatio > 0 && _collateralRatio <= RATIO_BASE, "AssetToken: Invalid ratio");
        require(initialOwner != address(0), "AssetToken: Invalid owner");
        
        registry = TABRegistry(_registry);
        collateralRatio = _collateralRatio;
    }


    /**
     * @dev 使用资产NFT作为抵押品铸造通证
     * @param assetId 资产NFT ID
     * @param amount 要铸造的通证数量
     * @return success 操作是否成功
     */
    function mintWithCollateral(
        uint256 assetId,
        uint256 amount
    ) external nonReentrant returns (bool) {
        address assetOwner = registry.ownerOf(assetId);
        require(assetOwner == msg.sender, "AssetToken: Not asset owner");
        require(amount > 0, "AssetToken: Invalid amount");

        TABRegistry.Asset memory asset = registry.getAsset(assetId);
        require(asset.isActive, "AssetToken: Asset not active");

        // 使用内置算术溢出检查[citation:3][citation:5]
        uint256 maxMintable = (asset.currentValue * collateralRatio) / RATIO_BASE;
        uint256 newTotalMinted = collateralRecords[assetId].mintedAmount + amount;

        require(newTotalMinted <= maxMintable, "AssetToken: Exceeds collateral");

        if (collateralRecords[assetId].mintedAmount == 0) {
            collateralRecords[assetId] = CollateralInfo({
                assetId: assetId,
                collateralValue: asset.currentValue,
                mintedAmount: amount,
                liquidationThreshold: 15000, // 150%
                isActive: true
            });
            userCollaterals[msg.sender].push(assetId);
        } else {
            collateralRecords[assetId].mintedAmount = newTotalMinted;
            collateralRecords[assetId].collateralValue = asset.currentValue;
        }

        _mint(msg.sender, amount);

        emit TokensMinted(assetId, msg.sender, amount);
        return true;
    }

    /**
     * @dev 偿还通证并赎回抵押品
     * @param assetId 资产NFT ID
     * @param amount 要偿还的通证数量
     * @return success 操作是否成功
     */
    function redeemCollateral(
        uint256 assetId,
        uint256 amount
    ) external nonReentrant returns (bool) {
        require(collateralRecords[assetId].isActive, "AssetToken: Not active");
        require(registry.ownerOf(assetId) == msg.sender, "AssetToken: Not owner");
        require(amount > 0, "AssetToken: Invalid amount");

        CollateralInfo storage collateral = collateralRecords[assetId];
        require(amount <= collateral.mintedAmount, "AssetToken: Exceeds minted");

        // 使用内置算术溢出检查
        collateral.mintedAmount -= amount;
        _burn(msg.sender, amount);

        if (collateral.mintedAmount == 0) {
            collateral.isActive = false;
            _removeUserCollateral(msg.sender, assetId);
        }

        emit TokensRedeemed(assetId, msg.sender, amount);
        return true;
    }

    /**
     * @dev 内部函数：移除用户的抵押记录
     * @param user 用户地址
     * @param assetId 要移除的资产ID
     */
    function _removeUserCollateral(
        address user,
        uint256 assetId
    ) internal {
        uint256[] storage userAssets = userCollaterals[user];
        for (uint256 i = 0; i < userAssets.length; i++) {
            if (userAssets[i] == assetId) {
                userAssets[i] = userAssets[userAssets.length - 1];
                userAssets.pop();
                break;
            }
        }
    }
}