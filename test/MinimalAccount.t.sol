// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test} from "forge-std/Test.sol";
import {MinimalAccount} from "../src/ethereum/minimalAccount.sol";
import {HelperConfig} from "../script/Helperconfig.s.sol";
import {DeployMinimal} from "../script/DeployMiminal.s.sol";
import{ERC20Mock} from "../lib/openzeppelin-contracts/contracts/mocks/token/ERC20Mock.sol";
import {SenderPackedUserOP,PackedUserOperation} from "../script/SenderPackedUserOP.s.sol";
import{IEntryPoint} from "../lib/account-abstraction/contracts/interfaces/IEntryPoint.sol";

import {MessageHashUtils} from "@openzeppelin/contracts/utils/cryptography/MessageHashUtils.sol";
import {ECDSA} from "@openzeppelin/contracts/utils/cryptography/ECDSA.sol";

contract MinimalAccountTest is Test{
    HelperConfig helperConfig;

    using MessageHashUtils for bytes32;

    MinimalAccount minimalAccount;
    ERC20Mock usdc;
    uint256 constant AMOUNT= 1e18;
    address randomUser= makeAddr("randomUser");

    SenderPackedUserOP senderPackedUserOP;

    function setUp() public {
        DeployMinimal deployer=new DeployMinimal();
        (minimalAccount,helperConfig)=deployer.deployMinimalAccount();
        usdc=new ERC20Mock();
        senderPackedUserOP= new SenderPackedUserOP();
    }

    //USDC Approval
    //msg.sender => minimal account => entry point => call target contract
    //approve some ammount of USDC to the entry point contract



    function testOwnerCanExecuteCommands() public {
        assertEq(usdc.balanceOf(address(minimalAccount)),0  );
        address dest = address(usdc);
        uint256 value= 0 ;
        bytes memory functionData= abi.encodeWithSelector(ERC20Mock.mint.selector,address(minimalAccount),AMOUNT);
        
        vm.prank(minimalAccount.owner());   
       
       
        minimalAccount.execute(dest,value,functionData);

        assertEq(usdc.balanceOf(address(minimalAccount)),AMOUNT  );

    }

    function testNonOwnerCannotExecuteCommands() public {
        address dest = address(usdc);
        uint256 value= 0 ;
        bytes memory functionData= abi.encodeWithSelector(ERC20Mock.mint.selector,address(minimalAccount),AMOUNT);
        
        vm.prank(randomUser);   
       
       
        vm.expectRevert(MinimalAccount.MinimalAccount__NotFromEntryPointOrOwner.selector);
        minimalAccount.execute(dest,value,functionData);

        assertEq(usdc.balanceOf(address(minimalAccount)),0  );

    }


    function testRecoverSignedUserOperation() public {
        //create a user operation
        assertEq(usdc.balanceOf(address(minimalAccount)), 0);
        //sign the user operation
        address dest = address(usdc);
        uint256 value= 0 ;
        //recover the signer from the user operation
            bytes memory functionData= abi.encodeWithSelector(ERC20Mock.mint.selector,address(minimalAccount),AMOUNT);

            bytes32 memory executeCallData=abi.encodeWithSelector(MinimalAccount.execute.selector,dest,value,functionData);
            PackedUserOperation memory PackedUserOp= senderPackedUserOP.generatedSignedUserOperation(executeCallData,helperConfig.getConfig());


            bytes32 userOpHash =IEntryPoint(helperConfig.getConfig().entryPoint).getUserOpHash(PackedUserOp);
            bytes32 digest=  userOpHash.toEthSignedMessageHash();

            address actualSigner=ECDSA.recover(digest,PackedUserOp.signature);
        //assert that the recovered signer is correct
            assertEq(actualSigner, minimalAccount.owner());

    } 


    function testValidationUserOp() public {
        //create a user operation
        //validate the user operation
        //assert that the user operation is valid


          //create a user operation
        assertEq(usdc.balanceOf(address(minimalAccount)), 0);
        //sign the user operation
        address dest = address(usdc);
        uint256 value= 0 ;
        //recover the signer from the user operation
            bytes memory functionData= abi.encodeWithSelector(ERC20Mock.mint.selector,address(minimalAccount),AMOUNT);

            bytes32 memory executeCallData=abi.encodeWithSelector(MinimalAccount.execute.selector,dest,value,functionData);
            PackedUserOperation memory PackedUserOp= senderPackedUserOP.generatedSignedUserOperation(executeCallData,helperConfig.getConfig(),address(minimalAccount));


            bytes32 userOpHash =IEntryPoint(helperConfig.getConfig().entryPoint).getUserOpHash(PackedUserOp);
            bytes32 digest=  userOpHash.toEthSignedMessageHash();

            uint256 missingAccountFund=1e18;


        vm.prank(helperConfig.getConfig().entryPoint);
    
        //assert that the recovered signer is correct
        uint256 validationResult= minimalAccount.validateUserOp(PackedUserOp,userOpHash,missingAccountFund);
        assertEq(validationResult,0);




}


function testEntryPointCanExecuteUserOp() public {
    //create a user operation
    //send the user operation to the entry point contract
    //assert that the user operation was executed

      //create a user operation
        assertEq(usdc.balanceOf(address(minimalAccount)), 0);
        //sign the user operation
        address dest = address(usdc);
        uint256 value= 0 ;
        //recover the signer from the user operation
            bytes memory functionData= abi.encodeWithSelector(ERC20Mock.mint.selector,address(minimalAccount),AMOUNT);

            bytes32 memory executeCallData=abi.encodeWithSelector(MinimalAccount.execute.selector,dest,value,functionData);
            PackedUserOperation memory PackedUserOp= senderPackedUserOP.generatedSignedUserOperation(executeCallData,helperConfig.getConfig(),address(minimalAccount));


            bytes32 userOpHash =IEntryPoint(helperConfig.getConfig().entryPoint).getUserOpHash(PackedUserOp);
            bytes32 digest=  userOpHash.toEthSignedMessageHash();

            uint256 missingAccountFund=1e18;


        vm.prank(helperConfig.getConfig().entryPoint);
    
            helperConfig.getConfig().entryPoint.call(abi.encodeWithSelector(IEntryPoint.handleOps.selector, PackedUserOp, randomUser));

            assertEq(usdc.balanceOf(address(minimalAccount)), AMOUNT);

}
}