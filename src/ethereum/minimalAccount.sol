// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {IAccount} from "./lib/account-abstraction/contracts/interfaces/IAccount.sol";

import {PackedUserOperation} from "./lib/account-abstraction/contracts/interfaces/PackedUserOperation.sol";

import{MessageHashUtils} from "./lib/openzeppelin-contracts/contracts/utils/cryptography/MessageHashUtils.sol";
import {Ownable} from "./lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import{ECDSA} from "./lib/openzeppelin-contracts/contracts/utils/cryptography/ECDSA.sol";

import {SIG_VALIDATION_FAILED,SIG_VALIDATION_SUCCESS} from "./lib/account-abstraction/contracts/core/Helpers.sol";

import{IEntryPoint } from "./lib/account-abstraction/contracts/interfaces/IEntryPoint.sol";


contract MinimalAccount is IAccount,Ownable{
    IEntryPoint private immutable i_entryPoint;
    error MinimalAccount__NotFromEntryPoint();
    error MinimalAccount__NotFromEntryPointOrOwner();
    error MinimalAccount__CallFailed( bytes result);
modifier requireFromEntryPoint() {
    if(msg.sender != address(i_entryPoint)){
        revert MinimalAccount__NotFromEntryPoint();

    }
    _;
}

    modifier requireFromEntryPointOrOwner() {
        if(msg.sender !=address(i_entryPoint) && msg.sender != owner()){
            revert MinimalAccount__NotFromEntryPointOrOwner();
        }

         
        _;
    }

   


    //entryPoint => this contract
    // unit256 public constant SIG_VALIDATION_FAILED=0;
    // uint256     public constant SIG_VALIDATION_SUCCESS=1;

    constructor(address entryPoint) Ownable(msg.sender){
        i_entryPoint=IEntryPoint(entryPoint);

    }
    receive() payable external{}

    // A signature is valid,if it's the miminal account contract owner

     function validateUserOp(
        PackedUserOperation calldata userOp,
        bytes32 userOpHash,
        uint256 missingAccountFunds
    ) external  requireFromEntryPoint() returns (uint256 validationData)  {

       validationData=  _validateSignature(userOp,userOpHash);
       _payPreFund(missingAccountFunds);
    }
    


    function excute(address dest,uint256 value,bytes calldata funcData) external requireFromEntryPointOrOwner{
        (bool success,bytes memory result)=dest.call{value:value}(funcData);
        if(!success){
            revert MinimalAccount__CallFailed(result);
        }

    }

    function _validateSignature(PackedUserOperation calldata userOp,bytes32 userOpHash) internal view returns(uint256 validationData){

        bytes32 ethSignedMessageHash= MessageHashUtils.toEthSignedMessageHash(userOpHash);
       address signer= ECDSA.recover(toEthSignedMessageHash,userOp.signature);

       if(signer !=owner()){
        return SIG_VALIDATION_FAILED;
       }
       else{
        return SIG_VALIDATION_SUCCESS;
       }


    }

    function _payPreFund(uint256 missingAmountFund) internal returns(uint256){

        if(missingAmountFund !=0){
            (bool success,)=payable(msg.sender).call{value:missingAccountFund,gas:type(uint256).max}("");

            (success);
        }

    }


    function getEntryPoint() external view returns(address){
        return address(i_entryPoint);

    }
}