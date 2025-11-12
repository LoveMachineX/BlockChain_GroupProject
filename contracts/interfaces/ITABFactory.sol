// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

/**
 * @title ITABFactory
 * @dev TAB协议工厂合约接口
 * 定义协议部署和管理的标准接口
 */
interface ITABFactory {
    /**
     * @dev 已部署协议信息结构
     */
    struct DeployedProtocol {
        address registry;
        address oracleData;
        address assetToken;
        address owner;
        uint256 deployedAt;
        string tokenName;
        string tokenSymbol;
    }

    /**
     * @dev 当新协议部署时触发
     */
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
     * @dev 部署完整协议套件
     * @param tokenName 通证名称
     * @param tokenSymbol 通证符号
     * @param collateralRatio 抵押率
     * @return registry 注册表合约地址
     * @return oracleData 预言机数据合约地址
     * @return assetToken 资产通证合约地址
     */
    function deployProtocol(
        string calldata tokenName,
        string calldata tokenSymbol,
        uint256 collateralRatio
    ) external returns (
        address registry,
        address oracleData,
        address assetToken
    );

    /**
     * @dev 获取用户部署的所有协议
     * @param user 用户地址
     * @return 用户部署的协议数组
     */
    function getUserProtocols(address user) external view returns (DeployedProtocol[] memory);

    /**
     * @dev 获取用户部署的协议数量
     * @param user 用户地址
     * @return 协议数量
     */
    function getUserProtocolCount(address user) external view returns (uint256);

    /**
     * @dev 检查地址是否为已部署的协议组件
     * @param component 要检查的地址
     * @return 是否为协议组件
     */
    function isProtocolComponent(address component) external view returns (bool);

    /**
     * @dev 获取最新的协议部署信息
     * @param user 用户地址
     * @return 最新的协议信息
     */
    function getLatestProtocol(address user) external view returns (DeployedProtocol memory);
}