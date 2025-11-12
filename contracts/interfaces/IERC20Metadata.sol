// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "./IERC20.sol";

/**
 * @title IERC20Metadata
 * @dev ERC20通证的可选元数据接口
 * 遵循EIP-20标准扩展
 */
interface IERC20Metadata is IERC20 {
    /**
     * @dev 返回通证的名称
     */
    function name() external view returns (string memory);

    /**
     * @dev 返回通证的符号
     */
    function symbol() external view returns (string memory);

    /**
     * @dev 返回通证使用的小数位数
     */
    function decimals() external view returns (uint8);
}