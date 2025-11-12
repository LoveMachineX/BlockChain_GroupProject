// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "./interfaces/IOracleData.sol";

/**
 * @title TABRegistry
 * @dev 资产注册核心合约 - 完整修复
 */
contract TABRegistry is ERC721, ReentrancyGuard, Ownable {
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

    uint256 private _nextAssetId;
    IOracleData public immutable oracleData;

    mapping(uint256 => Asset) public assets;
    mapping(address => bool) public authorizedMinters;

    event AssetRegistered(
        uint256 indexed assetId,
        address indexed owner,
        uint256 initialValue,
        string metadataHash,
        address tokenContract
    );

    event AssetStatusUpdated(
        uint256 indexed assetId,
        uint256 newValue,
        bool isActive
    );

    modifier onlyAuthorizedMinter() {
        require(authorizedMinters[msg.sender], "TAB: Unauthorized minter");
        _;
    }

    /**
     * @dev 构造函数 - 完整修复
     * @param _oracleData 预言机数据合约地址
     * @param initialOwner 合约所有者地址
     */
    constructor(
        address _oracleData,
        address initialOwner
    ) 
        ERC721("TABAsset", "TABA") 
        Ownable(initialOwner) 
    {
        require(_oracleData != address(0), "TAB: Invalid oracle address");
        require(initialOwner != address(0), "TAB: Invalid owner address");
        
        oracleData = IOracleData(_oracleData);
        _nextAssetId = 1;
        authorizedMinters[initialOwner] = true;
    }

    // 1. External functions
    /**
     * @dev 注册新资产（仅限授权地址调用）
     * @param assetOwner 资产所有者地址
     * @param initialValue 资产初始价值
     * @param metadataHash 资产元数据哈希
     * @param tokenContract 对应的映射通证合约地址
     * @return assetId 新注册的资产ID
     */
    function registerAsset(
        address assetOwner,
        uint256 initialValue,
        string calldata metadataHash, // Use calldata for gas efficiency[citation:6]
        address tokenContract,
        bytes calldata oracleSignature
    ) external onlyAuthorizedMinter returns (uint256) {
        require(assetOwner != address(0), "TAB: Invalid owner address");
        require(initialValue > 0, "TAB: Invalid initial value");
        // Signature verification logic would be implemented here

        uint256 assetId = _nextAssetId;
        _nextAssetId++;

        _mint(assetOwner, assetId);

        assets[assetId] = Asset({
            assetId: assetId,
            owner: assetOwner,
            initialValue: initialValue,
            currentValue: initialValue,
            registrationDate: block.timestamp,
            isActive: true,
            metadataHash: metadataHash,
            tokenContract: tokenContract
        });

        emit AssetRegistered(
            assetId,
            assetOwner,
            initialValue,
            metadataHash,
            tokenContract
        );

        return assetId;
    }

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
    ) external {
        require(
            oracleData.isAuthorizedOracle(msg.sender),
            "TAB: Only authorized oracle"
        );
        require(_ownerOf(assetId) != address(0), "TAB: Asset does not exist");

        assets[assetId].currentValue = newValue;
        assets[assetId].isActive = isActive;

        emit AssetStatusUpdated(assetId, newValue, isActive);
    }

    // 2. Public functions
    /**
     * @dev 获取资产信息
     * @param assetId 资产ID
     * @return 完整的资产信息结构体
     */
    function getAsset(uint256 assetId) public view returns (Asset memory) {
        require(_ownerOf(assetId) != address(0), "TAB: Asset does not exist");
        return assets[assetId];
    }

    /**
     * @dev 授权或取消授权铸币者
     * @param minter 铸币者地址
     * @param authorized 是否授权
     */
    function setAuthorizedMinter(
        address minter,
        bool authorized
    ) public onlyOwner {
        require(minter != address(0), "TAB: Invalid minter address");
        authorizedMinters[minter] = authorized;
    }
}