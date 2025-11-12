// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

/**
 * @title IERC20
 * @dev ERC20标准接口，遵循EIP-20标准
 * 来源：https://eips.ethereum.org/EIPS/eip-20
 */
interface IERC20 {
    /**
     * @dev 当通证从`from`账户转移到`to`账户时触发
     */
    event Transfer(address indexed from, address indexed to, uint256 value);

    /**
     * @dev 当`spender`获得`owner`的通证授权时触发
     * `value`是新的授权额度
     */
    event Approval(address indexed owner, address indexed spender, uint256 value);

    /**
     * @dev 返回通证的总供应量
     */
    function totalSupply() external view returns (uint256);

    /**
     * @dev 返回`account`账户持有的通证数量
     */
    function balanceOf(address account) external view returns (uint256);

    /**
     * @dev 将`amount`通证从调用者账户转移到`to`账户
     * 返回一个布尔值表示操作是否成功
     * 触发 {Transfer} 事件
     */
    function transfer(address to, uint256 amount) external returns (bool);

    /**
     * @dev 返回`spender`代表`owner`花费的通证剩余额度
     * 默认值为0
     * 当调用 {approve} 或 {transferFrom} 时此值会改变
     */
    function allowance(address owner, address spender) external view returns (uint256);

    /**
     * @dev 将`amount`通证授权给`spender`使用
     * 返回一个布尔值表示操作是否成功
     * 触发 {Approval} 事件
     */
    function approve(address spender, uint256 amount) external returns (bool);

    /**
     * @dev 使用授权机制从`from`账户转移`amount`通证到`to`账户
     * 然后从调用者的授权额度中扣除`amount`
     * 返回一个布尔值表示操作是否成功
     * 触发 {Transfer} 事件
     */
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
}