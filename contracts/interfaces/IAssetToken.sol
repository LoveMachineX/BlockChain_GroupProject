// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "./IERC20Metadata.sol";
import "./ITABRegistry.sol";

/**
 * @title IAssetToken
 * @dev 资产映射通证接口
 * 定义基于资产抵押铸造通证的标准接口
 */
interface IAssetToken is IERC20Metadata {
    /**
     * @dev 抵押品信息结构
     */
    struct CollateralInfo {
        uint256 assetId;
        uint256 collateralValue;
        uint256 mintedAmount;
        uint256 liquidationThreshold;
        bool isActive;
    }

    /**
     * @dev 当通证铸造时触发
     */
    event TokensMinted(
        uint256 indexed assetId,
        address indexed user,
        uint256 amount
    );

    /**
     * @dev 当通证赎回时触发
     */
    event TokensRedeemed(
        uint256 indexed assetId,
        address indexed user,
        uint256 amount
    );

    /**
     * @dev 当清算被触发时触发
     */
    event LiquidationTriggered(
        uint256 indexed assetId,
        address liquidator,
        uint256 liquidatedAmount
    );

    /**
     * @dev 当抵押率更新时触发
     */
    event CollateralRatioUpdated(
        uint256 oldRatio,
        uint256 newRatio,
        address indexed by
    );

    /**
     * @dev 使用资产NFT作为抵押品铸造通证
     * @param assetId 资产NFT ID
     * @param amount 要铸造的通证数量
     * @return success 操作是否成功
     */
    function mintWithCollateral(
        uint256 assetId,
        uint256 amount
    ) external returns (bool);

    /**
     * @dev 偿还通证并赎回抵押品
     * @param assetId 资产NFT ID
     * @param amount 要偿还的通证数量
     * @return success 操作是否成功
     */
    function redeemCollateral(
        uint256 assetId,
        uint256 amount
    ) external returns (bool);

    /**
     * @dev 清算抵押不足的资产
     * @param assetId 资产NFT ID
     */
    function liquidate(uint256 assetId) external;

    /**
     * @dev 检查抵押品健康状况
     * @param assetId 资产ID
     * @return ratio 当前抵押率
     * @return isHealthy 是否健康（高于清算阈值）
     */
    function getCollateralHealth(uint256 assetId) external view returns (uint256 ratio, bool isHealthy);

    /**
     * @dev 获取抵押记录
     * @param assetId 资产ID
     * @return 抵押品信息结构
     */
    function getCollateralRecord(uint256 assetId) external view returns (CollateralInfo memory);

    /**
     * @dev 获取用户的所有抵押资产
     * @param user 用户地址
     * @return 用户抵押的资产ID数组
     */
    function getUserCollaterals(address user) external view returns (uint256[] memory);

    /**
     * @dev 获取注册表合约地址
     * @return 资产注册表合约地址
     */
    function registry() external view returns (address);

    /**
     * @dev 获取当前抵押率
     * @return 抵押率（基于RATIO_BASE）
     */
    function collateralRatio() external view returns (uint256);

    /**
     * @dev 更新抵押率（仅所有者）
     * @param newRatio 新的抵押率
     */
    function updateCollateralRatio(uint256 newRatio) external;

    /**
     * @dev 获取比率基数
     * @return 比率基数（用于百分比计算）
     */
    function RATIO_BASE() external view returns (uint256);
}