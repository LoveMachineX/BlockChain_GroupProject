// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

/**
 * @title IOracleData
 * @dev 预言机数据接口
 * 定义资产数据管理和预言机授权的标准接口
 */
interface IOracleData {
    /**
     * @dev 资产数据结构
     */
    struct AssetData {
        uint256 value;
        bool isActive;
        uint256 lastUpdated;
        address updatedBy;
    }

    /**
     * @dev 当资产数据更新时触发
     */
    event AssetDataUpdated(
        uint256 indexed assetId,
        uint256 newValue,
        bool isActive,
        address indexed oracle
    );

    /**
     * @dev 当预言机授权状态改变时触发
     */
    event OracleAuthorizationChanged(
        address indexed oracle,
        bool authorized,
        address indexed by
    );

    /**
     * @dev 更新单个资产数据
     * @param assetId 资产ID
     * @param newValue 新的资产价值
     * @param isActive 资产是否活跃
     */
    function updateAssetData(
        uint256 assetId,
        uint256 newValue,
        bool isActive
    ) external;

    /**
     * @dev 批量更新资产数据
     * @param assetIds 资产ID数组
     * @param newValues 新的资产价值数组
     * @param activeStatuses 资产活跃状态数组
     */
    function batchUpdateAssetData(
        uint256[] calldata assetIds,
        uint256[] calldata newValues,
        bool[] calldata activeStatuses
    ) external;

    /**
     * @dev 获取资产价值
     * @param assetId 资产ID
     * @return 资产当前价值
     */
    function getAssetValue(uint256 assetId) external view returns (uint256);

    /**
     * @dev 获取资产状态
     * @param assetId 资产ID
     * @return 资产是否活跃
     */
    function getAssetStatus(uint256 assetId) external view returns (bool);

    /**
     * @dev 获取完整的资产数据
     * @param assetId 资产ID
     * @return 完整的资产数据结构
     */
    function getAssetData(uint256 assetId) external view returns (AssetData memory);

    /**
     * @dev 检查地址是否为授权预言机
     * @param oracle 要检查的地址
     * @return 是否为授权预言机
     */
    function isAuthorizedOracle(address oracle) external view returns (bool);

    /**
     * @dev 添加授权预言机
     * @param oracle 要授权的预言机地址
     */
    function addAuthorizedOracle(address oracle) external;

    /**
     * @dev 移除授权预言机
     * @param oracle 要移除的预言机地址
     */
    function removeAuthorizedOracle(address oracle) external;
}