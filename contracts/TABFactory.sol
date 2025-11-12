// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/access/Ownable.sol";
import "./TABRegistry.sol";
import "./AssetToken.sol";
import "./OracleData.sol";

/**
 * @title TABFactory
 * @dev 协议工厂合约 - 完整修复所有构造函数调用
 */
contract TABFactory is Ownable {
    struct DeployedProtocol {
        address registry;
        address oracleData;
        address assetToken;
        address owner;
        uint256 deployedAt;
        string tokenName;
        string tokenSymbol;
    }
    
    mapping(address => DeployedProtocol[]) public userProtocols;
    mapping(address => bool) public isDeployedProtocol;
    
    event ProtocolDeployed(
        address indexed owner,
        address registry,
        address oracleData,
        address assetToken,
        string tokenName,
        string tokenSymbol,
        uint256 collateralRatio
    );

    /**
     * @dev 构造函数 - 工厂合约本身也需要传递 initialOwner
     */
    constructor() Ownable(msg.sender) {
        // 工厂合约的所有者设置为部署者
    }

    /**
     * @dev 部署完整协议套件 - 修复所有构造函数调用
     */
    function deployProtocol(
        string calldata tokenName,
        string calldata tokenSymbol,
        uint256 collateralRatio
    ) external returns (
        address registry,
        address oracleData,
        address assetToken
    ) {
        require(collateralRatio > 0 && collateralRatio <= 8000, "Factory: Invalid ratio");
        require(bytes(tokenName).length > 0, "Factory: Empty token name");
        require(bytes(tokenSymbol).length > 0, "Factory: Empty token symbol");

        // 1. 首先部署 OracleData，传递 msg.sender 作为 initialOwner
        oracleData = address(new OracleData(msg.sender));
        
        // 2. 部署 TABRegistry，传递 oracleData 和 msg.sender
        registry = address(new TABRegistry(oracleData, msg.sender));
        
        // 3. 部署 AssetToken，传递所有必要参数
        assetToken = address(new AssetToken(
            tokenName,
            tokenSymbol,
            registry,
            collateralRatio,
            msg.sender  // 传递 initialOwner
        ));

        // 记录部署信息
        DeployedProtocol memory newProtocol = DeployedProtocol({
            registry: registry,
            oracleData: oracleData,
            assetToken: assetToken,
            owner: msg.sender,
            deployedAt: block.timestamp,
            tokenName: tokenName,
            tokenSymbol: tokenSymbol
        });
        
        userProtocols[msg.sender].push(newProtocol);
        isDeployedProtocol[registry] = true;
        isDeployedProtocol[oracleData] = true;
        isDeployedProtocol[assetToken] = true;

        emit ProtocolDeployed(
            msg.sender,
            registry,
            oracleData,
            assetToken,
            tokenName,
            tokenSymbol,
            collateralRatio
        );
    }

    /**
     * @dev 获取用户部署的所有协议
     */
    function getUserProtocols(
        address user
    ) external view returns (DeployedProtocol[] memory) {
        return userProtocols[user];
    }
    
    /**
     * @dev 获取用户协议数量
     */
    function getUserProtocolCount(address user) external view returns (uint256) {
        return userProtocols[user].length;
    }
    
    /**
     * @dev 检查地址是否为已部署的协议组件
     */
    function isProtocolComponent(address component) external view returns (bool) {
        return isDeployedProtocol[component];
    }
}