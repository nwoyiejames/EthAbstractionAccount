// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import{Script} from "forge-std/Script.sol";
 import {MinimalAccount} from "../src/ethereum/minimalAccount.sol";
 import {HelperConfig } from "./Helperconfig.s.sol";

contract DeployMinimal is Script {
HelperConfig helperConfig;
    function run( ) external{
      

    }


    function deployMinimalAccount(address entryPoint) public returns (MinimalAccount memory, HelperConfig memory) {
       helperConfig=new HelperConfig();
      HelperConfig.networkConfig  memory config=helperconfig.getConfig();


      vm.startBroadcast(config.account);
      MinimalAccount minimalAccount= new MinimalAccount(config.entryPoint);
      minimalAccount.transferOwnership(config.account);
      vm.stopBroadcast();
      
       return (minimalAccount,helperConfig);
    }
   

}