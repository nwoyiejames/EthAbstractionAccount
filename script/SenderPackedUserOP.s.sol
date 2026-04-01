// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import{Script} from "forge-std/Script.sol";
import {PackedUserOperation} from "../lib/account-abstraction/contracts/interfaces/PackedUserOperation.sol";
import {HelperConfig} from  "./Helperconfig.s.sol";

import {IEntryPoint} from "../lib/account-abstraction/contracts/interfaces/IEntryPoint.sol";

import {MessaageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessaageHashUtils.sol";
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {MinimalAccount} from "../src/ethereum/minimalAccount.sol";
contract SenderPackedUserOP is Script {
    using MessaageHashUtils for bytes32;
  HelperConfig helperConfig;
    

    function run() external {
        //create a user operation
        //pack the user operation
        //send the user operation to the entry point contract
          helperConfig=new HelperConfig();
          address dest=0x1234567890123456789012345678901234567890;//abritrum account
            uint256 value=0;
            bytes32 memory funtionData=abi.encodeWithSelector(IERC20.approve.selector,0x1234567890123456789012345678901234567890,1e18);

            bytes32 memory executeCallData=abi.encodeWithSelector(MinimalAccount.execute.selector,dest,value,functionData);

            PackedUserOperation memory userOp= generatedSignedUserOperation(executeCallData,helperConfig.getConfig().account,helperConfig.getConfig());

            PackedUserOperation[] memory ops= new PackedUserOperation[](1);
            ops[0]=userOp;
            vm.broadcast();
            IEntryPoint(helperConfig.getConfig().entryPoint).handleOps(ops, payable(address(this)));


        
    }



    function generatedSignedUserOperation(bytes32 memory callData, address sender, HelperConfig.NetworkConfig memory config) public  view  returns (PackedUserOperation memory) {
        uint256 nonce=vm.getNonce(sender)-1;
        PackedUserOperation memory unSignedUserOp = _generateUnsignedUserOperation(callData, sender, nonce);

        // get  the userOp hash

        bytes32 userOpHash =IEntryPoint(config.entryPoint).getUserOpHash(unSignedUserOp);

        bytes32 digest=  userOpHash.toEthSignedMessageHash();

        uint8 v; 
        bytes32 r;
         bytes32 s;
        uint256 ANVIL_DEFAULT_KEY=0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80;


         if(block.chainid==31337){
             //sign the user operation hash using the private key of the sender
             (v, r, s) = vm.sign(ANVIL_DEFAULT_KEY, digest);
            unSignedUserOp.signature = abi.encodePacked(r, s, v);

            return unSigendUserOp;
        }
        


        else if(block.chainid==300){
             //sign the user operation hash using the private key of the sender
             (v,  r, s) = vm.sign(sender, digest);
            unSignedUserOp.signature = abi.encodePacked(r, s, v);

            return unSigendUserOp;
        }

        else{

        //sign the user operation hash
         ( v,  r,  s) = vm.sign(sender, digest);
            unSignedUserOp.signature = abi.encodePacked(r, s, v);

            return unSigendUserOp;

        
        }


        //sign the user operation
        //unSignedUserOp.signature = hex"1234567890abcdef"; // Replace with actual signature generation logic

        //pack the user operation
        //send the user operation to the entry point contract
    }


    function _generateUnsignedUserOperation(bytes memory callData,address sender,uint256 nonce) internal pure returns (PackedUserOperation memory) {
        PackedUserOperation memory userOp;
        uint128 verificationGasLimit = 16456216; // Example value, adjust as needed
        uint128 callGasLimit = verificationGasLimit; // Example value, adjust as needed

        uint128 maxPriorityFeePerGas = 256; // Example value, adjust as needed
        uint128 maxFeePerGas = maxPriorityFeePerGas * 2; // Example value, adjust as needed
        userOp.sender = sender; 
        userOp.nonce = nonce; 
        userOp.initCode = hex""; // Replace with actual init code if needed
        userOp.callData = callData;
        userOp.accountGasLimits = bytes32(uint256(verificationGasLimit)<<128 | uint256(callGasLimit)); // Replace with actual gas limits
        userOp.preVerificationGas = verificationGasLimit; // Replace with actual pre-verification gas
        userOp.gasFees = bytes32(uint256(maxPriorityFeePerGas)<<128 | uint256(maxFeePerGas)); // Replace with actual gas fees
        userOp.paymasterAndData =hex""; // Replace with actual paymaster data if needed
        userOp.signature = hex""; // Signature will be added later
        return userOp;
    }
}