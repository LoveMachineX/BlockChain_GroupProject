// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

/**
 * @title IERC20SafeTransfer
 * @dev 安全ERC20转账操作接口
 * 提供带有返回值检查的安全转账方法
 */
interface IERC20SafeTransfer {
    /**
     * @dev 安全转账，如果失败会回滚交易
     * @param token 通证合约地址
     * @param to 接收地址
     * @param value 转账金额
     */
    function safeTransfer(
        address token,
        address to,
        uint256 value
    ) external;

    /**
     * @dev 安全转账From，如果失败会回滚交易
     * @param token 通证合约地址
     * @param from 发送地址
     * @param to 接收地址
     * @param value 转账金额
     */
    function safeTransferFrom(
        address token,
        address from,
        address to,
        uint256 value
    ) external;

    /**
     * @dev 安全授权，如果失败会回滚交易
     * @param token 通证合约地址
     * @param spender 授权地址
     * @param value 授权金额
     */
    function safeApprove(
        address token,
        address spender,
        uint256 value
    ) external;

    /**
     * @dev 安全增加授权额度
     * @param token 通证合约地址
     * @param spender 授权地址
     * @param value 增加的授权金额
     */
    function safeIncreaseAllowance(
        address token,
        address spender,
        uint256 value
    ) external;

    /**
     * @dev 安全减少授权额度
     * @param token 通证合约地址
     * @param spender 授权地址
     * @param value 减少的授权金额
     */
    function safeDecreaseAllowance(
        address token,
        address spender,
        uint256 value
    ) external;
}