// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import{Script,console2} from "forge-std/Script.sol";
import {MinimalAccount} from "../src/ethereum/minimalAccount.sol";
import {EntryPoint} from "../lib/account-abstraction/contracts/core/EntryPoint.sol";




contract HelperConfig is Script {
    address public entryPoint;
    error HelperConfig__ChainNotSupported();


    struct NetworkConfig{
        address entryPoint;
        address account;
        
    }


uint256 constant ETH_SEPOLIA_CHAIN_ID=11155111;
uint256 constant ZKYSYNC_SEPOLIA_CHAIN_ID=300;
uint256 constant LOCAL_CHAIN_ID=31337;
address constant BUNNER_WALLET=0x5FF179aBfE1bC8e7cB1A0eD2cB8dFfA4bC0a9e5;

address constant ANVIL_DEFAULT_ACCOUNT=0xf39Fd6e51aad88F6F4ce6aB8827279cffFb92266;

//0x5FF179aBfE1bC8e7cB1A0eD2cB8dFfA4bC0a9e5;
NetorkConfig public localNetworkConfig;

mapping(uint256 chain=>NetworkConfig) public networkConfig;

constructor(uint256 chainId){
    chainId=block.chainid;
    if(chainID==ETHETH_SEPOLIA_CHAIN_ID){
        return getZkSyncSepoliaConfig();
    }
    else if(chainId==ZKYSYNC_SEPOLIA_CHAIN_ID){
        return getZkSyncSepoliaConfig();
    }
     else if(chainId==LOCAL_CHAIN_ID){
        localNetworkConfig=getOcreateAnvilETHConfig();
        return localNetworkConfig;
    
    }else{
        revert HelperConfig__ChainNotSupported();
    }
}
   





function getEthSepoliaConfig() public pure returns (NetworkConfig memory){
    return NetworkConfig({
        entryPoint:0x5FF179aBfE1bC8e7cB1A0eD2cB8dFfA4bC0a9e5,
        account:BUNNER_WALLET
    });    

}

    function getZkSyncSepoliaConfig() public pure returns (NetworkConfig memory){
        return NetworkConfig({
            entryPoint:address(0),
            account:BUNNER_WALLET
        });           
}


function getOcreateAnvilETHConfig() public pure returns (NetworkConfig memory){
   if(localNetworkConfig.account !=address(0)){
    return localNetworkConfig;


   }
   console2.log("Deploying Mocks .....");
   vm.startBroadcast(ANVIL_DEFAULT_ACCOUNT);
    EntryPoint entryPointContract=new EntryPoint();
    vm.startBroadcast();

    localNetworkConfig=NetworkConfig({
        entryPoint:address(entryPointContract),
        account:ANVIL_DEFAULT_ACCOUNT
    });
    return localNetworkConfig;




}

function getConfig() public view returns (NetworkConfig memory){
   return getConfigByChain(block.chainid);
}



function getConfigByChainId(uint256 chainId) public view returns (NetworkConfig memory){
   if(chainId==LOCAL_CHAIN_ID){
    return getOcreateAnvilETHConfig();
    }else if(chainId==ETH_SEPOLIA_CHAIN_ID){
        return getEthSepoliaConfig();
    }
    else if(chainId==ZKYSYNC_SEPOLIA_CHAIN_ID){
        return getZkSyncSepoliaConfig();
    }
    else{
        revert HelperConfig__ChainNotSupported();
    }



}


function getConfigByChain(uint256 chainId) public view returns (NetworkConfig memory){
    if(networkConfig[chainId].entryPoint!=address(0)){
        return networkConfig[chainId];
    }else{
        revert HelperConfig__ChainNotSupported();
    }
}
}


