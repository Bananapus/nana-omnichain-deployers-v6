// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IJB721TiersHook} from "@bananapus/721-hook-v6/src/interfaces/IJB721TiersHook.sol";
import {JBRulesetConfig} from "@bananapus/core-v6/src/structs/JBRulesetConfig.sol";
import {JBSignedPermissionsData} from "@bananapus/core-v6/src/structs/JBSignedPermissionsData.sol";
import {JBTerminalConfig} from "@bananapus/core-v6/src/structs/JBTerminalConfig.sol";
import {JBOmnichain721Config} from "../structs/JBOmnichain721Config.sol";
import {JBSuckerDeploymentConfig} from "../structs/JBSuckerDeploymentConfig.sol";

/// @notice Extension interface for `JBOmnichainDeployer` exposing inline signed-permission overloads.
/// @dev Separate from `IJBOmnichainDeployer` so the base interface retains its ERC-165 interface ID.
interface IJBOmnichainDeployerSigned {
    /// @notice Deploy new suckers for an existing project, applying an inline signed permission grant to authorize
    /// this deployer in the same transaction.
    /// @param projectId The ID of the project to deploy suckers for.
    /// @param suckerDeploymentConfiguration The suckers to set up for the project.
    /// @param signedPermissions The signed permission grant targeting this deployer and `projectId`.
    /// @param signature The project owner's EIP-712 or ERC-1271 signature over `signedPermissions`.
    /// @return suckers The addresses of the deployed suckers.
    function deploySuckersFor(
        uint256 projectId,
        JBSuckerDeploymentConfig calldata suckerDeploymentConfiguration,
        JBSignedPermissionsData calldata signedPermissions,
        bytes calldata signature
    )
        external
        returns (address[] memory suckers);

    /// @notice Launches new rulesets for a project with a 721 tiers hook attached, applying an inline signed
    /// permission grant to authorize this deployer in the same transaction.
    /// @param projectId The ID of the project to launch the rulesets for.
    /// @param projectUri The project's metadata URI. Pass an empty string to leave it unchanged.
    /// @param deploy721Config The 721 hook deployment config (hook config + cash-out flag + salt).
    /// @param rulesetConfigurations The rulesets to launch. Custom data hooks are read from each ruleset's metadata.
    /// @param terminalConfigurations The terminals to set up for the project.
    /// @param memo A memo to pass along to the emitted event.
    /// @param signedPermissions The signed permission grant targeting this deployer and `projectId`.
    /// @param signature The project owner's EIP-712 or ERC-1271 signature over `signedPermissions`.
    /// @return rulesetId The ID of the newly launched rulesets.
    /// @return hook The 721 tiers hook that was deployed for the project.
    function launchRulesetsFor(
        uint256 projectId,
        string calldata projectUri,
        JBOmnichain721Config memory deploy721Config,
        JBRulesetConfig[] memory rulesetConfigurations,
        JBTerminalConfig[] calldata terminalConfigurations,
        string calldata memo,
        JBSignedPermissionsData calldata signedPermissions,
        bytes calldata signature
    )
        external
        returns (uint256 rulesetId, IJB721TiersHook hook);

    /// @notice Launches new rulesets for a project with a default (empty-tier) 721 hook, applying an inline signed
    /// permission grant to authorize this deployer in the same transaction.
    /// @param projectId The ID of the project to launch the rulesets for.
    /// @param projectUri The project's metadata URI. Pass an empty string to leave it unchanged.
    /// @param rulesetConfigurations The rulesets to launch.
    /// @param terminalConfigurations The terminals to set up for the project.
    /// @param memo A memo to pass along to the emitted event.
    /// @param signedPermissions The signed permission grant targeting this deployer and `projectId`.
    /// @param signature The project owner's EIP-712 or ERC-1271 signature over `signedPermissions`.
    /// @return rulesetId The ID of the newly launched rulesets.
    /// @return hook The 721 tiers hook that was deployed for the project.
    function launchRulesetsFor(
        uint256 projectId,
        string calldata projectUri,
        JBRulesetConfig[] memory rulesetConfigurations,
        JBTerminalConfig[] calldata terminalConfigurations,
        string calldata memo,
        JBSignedPermissionsData calldata signedPermissions,
        bytes calldata signature
    )
        external
        returns (uint256 rulesetId, IJB721TiersHook hook);

    /// @notice Queues new rulesets for a project with a 721 tiers hook attached, applying an inline signed permission
    /// grant to authorize this deployer in the same transaction.
    /// @param projectId The ID of the project to queue the rulesets for.
    /// @param deploy721Config The 721 hook deployment config (hook config + cash-out flag + salt).
    /// @param rulesetConfigurations The rulesets to queue. Custom data hooks are read from each ruleset's metadata.
    /// @param memo A memo to pass along to the emitted event.
    /// @param signedPermissions The signed permission grant targeting this deployer and `projectId`.
    /// @param signature The project owner's EIP-712 or ERC-1271 signature over `signedPermissions`.
    /// @return rulesetId The ID of the newly queued rulesets.
    /// @return hook The 721 tiers hook (newly deployed or carried forward from the previous ruleset).
    function queueRulesetsOf(
        uint256 projectId,
        JBOmnichain721Config memory deploy721Config,
        JBRulesetConfig[] memory rulesetConfigurations,
        string calldata memo,
        JBSignedPermissionsData calldata signedPermissions,
        bytes calldata signature
    )
        external
        returns (uint256 rulesetId, IJB721TiersHook hook);

    /// @notice Queues new rulesets for a project with a default (empty-tier) 721 hook, applying an inline signed
    /// permission grant to authorize this deployer in the same transaction.
    /// @param projectId The ID of the project to queue the rulesets for.
    /// @param rulesetConfigurations The rulesets to queue.
    /// @param memo A memo to pass along to the emitted event.
    /// @param signedPermissions The signed permission grant targeting this deployer and `projectId`.
    /// @param signature The project owner's EIP-712 or ERC-1271 signature over `signedPermissions`.
    /// @return rulesetId The ID of the newly queued rulesets.
    /// @return hook The 721 tiers hook carried forward from the previous ruleset.
    function queueRulesetsOf(
        uint256 projectId,
        JBRulesetConfig[] memory rulesetConfigurations,
        string calldata memo,
        JBSignedPermissionsData calldata signedPermissions,
        bytes calldata signature
    )
        external
        returns (uint256 rulesetId, IJB721TiersHook hook);
}
