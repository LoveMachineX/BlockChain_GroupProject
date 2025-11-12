// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/access/Ownable.sol";

/**
 * @title OracleData
 * @dev 预言机数据合约 - 修复构造函数
 */
contract OracleData is Ownable {
    struct AssetData {
        uint256 value;
        bool isActive;
        uint256 lastUpdated;
        address updatedBy;
    }
    
    mapping(uint256 => AssetData) public assetData;
    mapping(address => bool) public authorizedOracles;
    
    event AssetDataUpdated(
        uint256 indexed assetId,
        uint256 newValue,
        bool isActive,
        address indexed oracle
    );
    
    event OracleAuthorizationChanged(
        address indexed oracle,
        bool authorized,
        address indexed by
    );

    /**
     * @dev 构造函数 - 传递 initialOwner 参数
     * @param initialOwner 合约所有者地址
     */
    constructor(address initialOwner) Ownable(initialOwner) {
        require(initialOwner != address(0), "OracleData: Invalid owner");
        // 可以在这里初始化一些默认设置
    }

    modifier onlyAuthorizedOracle() {
        require(authorizedOracles[msg.sender], "OracleData: Unauthorized");
        _;
    }

    /**
     * @dev 更新资产数据
     */
    function updateAssetData(
        uint256 assetId,
        uint256 newValue,
        bool isActive
    ) external onlyAuthorizedOracle {
        require(assetId != 0, "OracleData: Invalid asset ID");
        
        assetData[assetId] = AssetData({
            value: newValue,
            isActive: isActive,
            lastUpdated: block.timestamp,
            updatedBy: msg.sender
        });
        
        emit AssetDataUpdated(assetId, newValue, isActive, msg.sender);
    }

    /**
     * @dev 批量更新资产数据
     */
    function batchUpdateAssetData(
        uint256[] calldata assetIds,
        uint256[] calldata newValues,
        bool[] calldata activeStatuses
    ) external onlyAuthorizedOracle {
        require(assetIds.length == newValues.length, "OracleData: Length mismatch");
        require(assetIds.length == activeStatuses.length, "OracleData: Length mismatch");
        
        for (uint256 i = 0; i < assetIds.length; i++) {
            require(assetIds[i] != 0, "OracleData: Invalid asset ID");
            
            assetData[assetIds[i]] = AssetData({
                value: newValues[i],
                isActive: activeStatuses[i],
                lastUpdated: block.timestamp,
                updatedBy: msg.sender
            });
            
            emit AssetDataUpdated(assetIds[i], newValues[i], activeStatuses[i], msg.sender);
        }
    }

    // 视图函数 - 遵循新版本最佳实践
    function getAssetValue(uint256 assetId) external view returns (uint256) {
        return assetData[assetId].value;
    }
    
    function getAssetStatus(uint256 assetId) external view returns (bool) {
        return assetData[assetId].isActive;
    }
    
    function getAssetData(uint256 assetId) external view returns (AssetData memory) {
        return assetData[assetId];
    }
    
    function isAuthorizedOracle(address oracle) external view returns (bool) {
        return authorizedOracles[oracle];
    }

    // 管理函数
    function addAuthorizedOracle(address oracle) external onlyOwner {
        require(oracle != address(0), "OracleData: Invalid oracle address");
        require(!authorizedOracles[oracle], "OracleData: Already authorized");
        
        authorizedOracles[oracle] = true;
        emit OracleAuthorizationChanged(oracle, true, msg.sender);
    }
    
    function removeAuthorizedOracle(address oracle) external onlyOwner {
        require(authorizedOracles[oracle], "OracleData: Not authorized");
        
        authorizedOracles[oracle] = false;
        emit OracleAuthorizationChanged(oracle, false, msg.sender);
    }
}