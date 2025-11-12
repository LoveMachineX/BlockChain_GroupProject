// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "./IOracleData.sol";

/**
 * @title ITABRegistry
 * @dev 资产注册表接口
 * 定义资产NFT注册和管理的标准接口
 */
interface ITABRegistry {
    /**
     * @dev 资产信息结构
     */
    struct Asset {
        uint256 assetId;
        address owner;
        uint256 initialValue;
        uint256 currentValue;
        uint256 registrationDate;
        bool isActive;
        string metadataHash;
        address tokenContract;
    }

    /**
     * @dev 当新资产注册时触发
     */
    event AssetRegistered(
        uint256 indexed assetId,
        address indexed owner,
        uint256 initialValue,
        string metadataHash,
        address tokenContract
    );

    /**
     * @dev 当资产状态更新时触发
     */
    event AssetStatusUpdated(
        uint256 indexed assetId,
        uint256 newValue,
        bool isActive
    );

    /**
     * @dev 当铸币者授权状态改变时触发
     */
    event MinterAuthorizationChanged(
        address indexed minter,
        bool authorized,
        address indexed by
    );

    /**
     * @dev 注册新资产
     * @param assetOwner 资产所有者地址
     * @param initialValue 资产初始价值
     * @param metadataHash 资产元数据IPFS哈希
     * @param tokenContract 对应的映射通证合约地址
     * @param oracleSignature 预言机签名（用于验证）
     * @return assetId 新注册的资产ID
     */
    function registerAsset(
        address assetOwner,
        uint256 initialValue,
        string calldata metadataHash,
        address tokenContract,
        bytes calldata oracleSignature
    ) external returns (uint256);

    /**
     * @dev 更新资产状态（仅预言机可调用）
     * @param assetId 资产ID
     * @param newValue 新的资产价值
     * @param isActive 资产是否活跃
     */
    function updateAssetStatus(
        uint256 assetId,
        uint256 newValue,
        bool isActive
    ) external;

    /**
     * @dev 获取资产信息
     * @param assetId 资产ID
     * @return 完整的资产信息结构
     */
    function getAsset(uint256 assetId) external view returns (Asset memory);

    /**
     * @dev 设置授权铸币者
     * @param minter 铸币者地址
     * @param authorized 是否授权
     */
    function setAuthorizedMinter(address minter, bool authorized) external;

    /**
     * @dev 检查地址是否为授权铸币者
     * @param minter 要检查的地址
     * @return 是否为授权铸币者
     */
    function isAuthorizedMinter(address minter) external view returns (bool);

    /**
     * @dev 获取预言机数据合约地址
     * @return 预言机数据合约地址
     */
    function oracleData() external view returns (IOracleData);

    /**
     * @dev 获取下一个可用的资产ID
     * @return 下一个资产ID
     */
    function getNextAssetId() external view returns (uint256);
}