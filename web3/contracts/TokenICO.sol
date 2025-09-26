// SPDX-License-Identifier: MIT 
pragma solidity ^0.8.0;

/**
 * @title TokenICO
 * @dev A gas-optimized ERC20 token ICO contract fro token sales.
 * 
 */

interface IERC20 {
    function transfer(address recipient, uint256 amount) external returns(bool);
    function balanceOf(address account) external view returns(uint256);
    function transferFrom(address sender, address recipient, uint256 amount) external returns(bool);
    function symbol() external view returns(string memory);
    function decimals() external view returns(uint8);
}

contract TokenICO {
    //STATE VEARIABLE
    address public immutable owner;
    address public saleToken;
    uint256 public ethPriceForToken = 0.001 ether;
    uint256 public tokensSold;
    //Event 
    event TokenPuchased(address indexed buyer, uint256 amountPaid, uint256 tokensBought);
    event PriceUpdated(uint256 oldPrice, uint256 newPrice);
    event SaleTokenSet(address indexed token);

    //Custom Errors for gas saving
    error onlyOwnerCanCall();
    error InvalidAddress();
    error InvalidPrice();
    error NotEthSent();
    error SaleTokenNotSet();
    error TokenTransferFailed();
    error EthTransferFailed();
    error NoTokenToWithdrw();
    error CannotReascuSaleToken();
    error NoTokensToRescue();
    error UseTokenFunction();

    modifier OnlyOwner(){
        if(msg.sender != owner) revert onlyOwnerCanCall();
        _;
    }

    constructor(){
        owner = msg.sender;
    }

    //PREVENT DIRECT ETH TRANSFERS
    receive() external payable{}

    //ADMIN FUNCTIONS
    function updatetTokenPrice(uint256 newPrice) external OnlyOwner{
        if(newPrice == 0) revert InvalidPrice();
        uint256 oldPrice = ethPriceForToken;
        ethPriceForToken = newPrice;
        emit PriceUpdated(oldPrice, newPrice);
    }

    function setSaleToken(address _token) external OnlyOwner {
        if(_token == address(0)) revert InvalidAddress();
        saleToken = _token;
        emit SaleTokenSet(_token);
    }

    function withdrawAllTokens() external OnlyOwner {
        address token = saleToken;
        uint256 balance = IERC20(token).balanceOf(address(this));
        if(balance == 0 ) revert NoTokenToWithdrw();
        if(!IERC20(token).transfer(owner, balance)) revert TokenTransferFailed();
    }

    //user Function 
    function buyToken() external payable {
        if(msg.value == 0) revert NotEthSent();

        address token = saleToken;
        if(token == address(0)) revert SaleTokenNotSet();
        IERC20 tokenConract = IERC20(token);

        uint8 decimals = tokenConract.decimals();
        uint256 tokenAmount = (msg.value * (10**decimals)) / ethPriceForToken;

        unchecked {
            tokensSold += tokenAmount;
        }

        if(!tokenConract.transfer(msg.sender,tokenAmount)) revert TokenTransferFailed();

        (bool success, ) = owner.call{value: msg.value}("");
        if(!success) revert EthTransferFailed();
        
        emit TokenPuchased(msg.sender,msg.value, tokenAmount);
    }

    function rescueTokens(address tokenAddress) external OnlyOwner{
        if(tokenAddress == saleToken) revert CannotReascuSaleToken();

        IERC20 tokenConract = IERC20(tokenAddress);
        uint256 balance = tokenConract.balanceOf(address(this));

        if(balance == 0) revert NoTokensToRescue();

        if(!tokenConract.transfer(owner,balance)) revert TokenTransferFailed();
    }

    // VIEW FUNCTION
    function getContractInfo() external view returns(
        address tokenAddress,
        string memory tokenSymbol,
        uint8 tokenDecimals,
        uint256 tokenBalance,
        uint256 ethPrice,
        uint256 totalSold
    ){
        address token = saleToken;
        IERC20 tokenContract = IERC20(token);
        return (
            token,
            tokenContract.symbol(),
            tokenContract.decimals(),
            tokenContract.balanceOf(address(this)),
            ethPriceForToken,
            tokensSold
        );
    }
}