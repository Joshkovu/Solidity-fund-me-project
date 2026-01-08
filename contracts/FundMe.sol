// SPDX-License-Identifier:MIT
pragma solidity 0.8.19;
//Get funds from users
//Withdraw funds
// Set a minimum funding value in USD

// constant and immutable keyword 

import {AggregatorV3Interface} from "@chainlink/contracts/src/v0.8/shared/interfaces/AggregatorV3Interface.sol";
library PriceConverter {
function getPrice()internal view returns (uint256){
 //Address 0x694AA1769357215DE4FAC081bf1f309aDC325306
 //ABI
 AggregatorV3Interface priceFeed = AggregatorV3Interface(0xfEefF7c3fB57d18C5C6Cdd71e45D2D0b4F9377bF);
 (, int256 price,,,)=priceFeed.latestRoundData();
 //price of ETH in terms of USD
 // 2000.00000000 has 8 decimal places
 return uint256(price * 1e10);
}
function getConversionRate(uint256 ethAmount)internal view returns(uint256){
    // 1 ETH ?
    // 2000.000000000000000000
 uint256 ethPrice = getPrice();
 // (2000.0000000000000000000 * 1.000000000000000000)/1e18
 // $2000 = 1ETH
 uint256 ethAmountInUsd = (ethPrice * ethAmount)/1e18;
 return ethAmountInUsd;
}
function getVerion()internal view returns (uint256){

return  AggregatorV3Interface(0xfEefF7c3fB57d18C5C6Cdd71e45D2D0b4F9377bF).version();
}
}

contract FundMe {
   using PriceConverter for uint256; //PriceConverter library 
   error NotOwner();

    uint256 public constant  MINIMUM_USD = 5 *1e18;
    address[] public funders;
    mapping(address => uint256 amountFunded) public addressToAmountFunded;
    address public immutable i_owner ;
 constructor(){
i_owner = msg.sender;
}
 function fund() public payable {
  //Allow users to send money 
  // Have a minimum $ sent 
   //1.How do i send ETH to this contract 
//    myValue =myValue +2 ;
    require( msg.value.getConversionRate()>= MINIMUM_USD, "Didn't send enough ETH"); // 1e18 = 1 ETH msg.value has 18 decimal places
  
   funders.push(msg.sender);
   addressToAmountFunded[msg.sender] +=  msg.value; 
 }
//What is a revert 
// Undo any options that have been done and send the remaining gas back

 function getVerion()internal view returns (uint256){
AggregatorV3Interface priceFeed = AggregatorV3Interface(0xfEefF7c3fB57d18C5C6Cdd71e45D2D0b4F9377bF);
return  priceFeed.version();
}


 function withdraw()public onlyOwner {
   // require(msg.sender == owner , "Must be owner!");
   for (uint256 funderIndex =0; funderIndex< funders.length; funderIndex ++){
      address funder = funders[funderIndex];
      addressToAmountFunded[funder] = 0;
   }
   funders = new address[](0); // resetting the array
   //transfer 
   // msg.sender = address
   // payable(msg.sender) = payable address
//   payable(msg.sender).transfer(address(this).balance);
//    //send
//   bool sendSuccess =  payable(msg.sender).send(address(this).balance);
//   require(sendSuccess,"Send failed");

   //call
   (bool callSuccess,)=payable(msg.sender).call{value:address(this).balance}("");
    require(callSuccess,"Call failed");
 }
 modifier onlyOwner(){
   //  require(msg.sender == i_owner , "Must be owner!");
   if (msg.sender != i_owner){revert NotOwner();}
    _;
 }
// What happens if someone sends Eth without  calling the fund function 
receive () external payable {
 fund();
}
fallback () external payable {
   fund();
}
}