// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IJB721TiersHook} from "@bananapus/721-hook-v6/src/interfaces/IJB721TiersHook.sol";
import {IJBController} from "@bananapus/core-v6/src/interfaces/IJBController.sol";
import {JBRulesetConfig} from "@bananapus/core-v6/src/structs/JBRulesetConfig.sol";
import {JBSignedPermissionsData} from "@bananapus/core-v6/src/structs/JBSignedPermissionsData.sol";
import {JBTerminalConfig} from "@bananapus/core-v6/src/structs/JBTerminalConfig.sol";
import {JBDeployerHookConfig} from "../structs/JBDeployerHookConfig.sol";
import {JBOmnichain721Config} from "../structs/JBOmnichain721Config.sol";
import {JBSuckerDeploymentConfig} from "../structs/JBSuckerDeploymentConfig.sol";

/// @notice Interface for launching Juicebox projects with a 721 tiers hook and cross-chain suckers, then coordinating
/// pay/cash-out logic through a data hook wrapper.
interface IJBOmnichainDeployer {
    /// @notice The controller used for every project launch and ruleset queue.
    /// @return controller The controller used for every project launch and ruleset queue.
    function CONTROLLER() external view returns (IJBController);

    /// @notice Get the extra data hook for a project and ruleset.
    /// @param projectId The ID of the project to get the extra data hook for.
    /// @param rulesetId The ID of the ruleset to get the extra data hook for.
    /// @return hook The extra data hook configured for the project/ruleset.
    function extraDataHookOf(
        uint256 projectId,
        uint256 rulesetId
    )
        external
        view
        returns (JBDeployerHookConfig memory hook);

    /// @notice Get the tiered 721 hook config for a project and ruleset.
    /// @param projectId The ID of the project to get the 721 hook for.
    /// @param rulesetId The ID of the ruleset to get the 721 hook for.
    /// @return hook The 721 tiers hook.
    /// @return useDataHookForCashOut Whether the 721 hook is used for cash outs.
    function tiered721HookOf(
        uint256 projectId,
        uint256 rulesetId
    )
        external
        view
        returns (IJB721TiersHook hook, bool useDataHookForCashOut);

    /// @notice Deploy new suckers for an existing project.
    /// @dev This flow forwards to `JBSuckerRegistry.deploySuckersFor`, which also applies the supplied token mappings
    /// on each newly deployed sucker. Existing projects therefore need both deployment authority and a project-level
    /// arrangement that lets the registry perform `MAP_SUCKER_TOKEN` for the same operation.
    /// @param projectId The ID of the project to deploy suckers for.
    /// @param suckerDeploymentConfiguration The suckers to set up for the project.
    /// @return suckers The addresses of the deployed suckers.
    function deploySuckersFor(
        uint256 projectId,
        JBSuckerDeploymentConfig calldata suckerDeploymentConfiguration
    )
        external
        returns (address[] memory suckers);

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

    /// @notice Creates a project with a 721 tiers hook attached and with suckers.
    /// @param owner The address to set as the owner of the project.
    /// @param projectUri The project's metadata URI.
    /// @param deploy721Config The 721 hook deployment config (hook config + cash-out flag + salt).
    /// @param rulesetConfigurations The rulesets to queue. Custom data hooks are read from each ruleset's metadata.
    /// @param terminalConfigurations The terminals to set up for the project.
    /// @param memo A memo to pass along to the emitted event.
    /// @param suckerDeploymentConfiguration The suckers to set up for the project.
    /// @return projectId The ID of the newly launched project.
    /// @return hook The 721 tiers hook that was deployed for the project.
    /// @return suckers The addresses of the deployed suckers.
    function launchProjectFor(
        address owner,
        string calldata projectUri,
        JBOmnichain721Config calldata deploy721Config,
        JBRulesetConfig[] memory rulesetConfigurations,
        JBTerminalConfig[] calldata terminalConfigurations,
        string calldata memo,
        JBSuckerDeploymentConfig calldata suckerDeploymentConfiguration
    )
        external
        payable
        returns (uint256 projectId, IJB721TiersHook hook, address[] memory suckers);

    /// @notice Creates a project with a default (empty-tier) 721 hook and with suckers.
    /// @param owner The address to set as the owner of the project.
    /// @param projectUri The project's metadata URI.
    /// @param rulesetConfigurations The rulesets to queue.
    /// @param terminalConfigurations The terminals to set up for the project.
    /// @param memo A memo to pass along to the emitted event.
    /// @param suckerDeploymentConfiguration The suckers to set up for the project.
    /// @return projectId The ID of the newly launched project.
    /// @return hook The 721 tiers hook that was deployed for the project.
    /// @return suckers The addresses of the deployed suckers.
    function launchProjectFor(
        address owner,
        string calldata projectUri,
        JBRulesetConfig[] memory rulesetConfigurations,
        JBTerminalConfig[] calldata terminalConfigurations,
        string calldata memo,
        JBSuckerDeploymentConfig calldata suckerDeploymentConfiguration
    )
        external
        payable
        returns (uint256 projectId, IJB721TiersHook hook, address[] memory suckers);

    /// @notice Launches new rulesets for a project with a 721 tiers hook attached.
    /// @param projectId The ID of the project to launch the rulesets for.
    /// @param projectUri The project's metadata URI. Pass an empty string to leave it unchanged.
    /// @param deploy721Config The 721 hook deployment config (hook config + cash-out flag + salt).
    /// @param rulesetConfigurations The rulesets to launch. Custom data hooks are read from each ruleset's metadata.
    /// @param terminalConfigurations The terminals to set up for the project.
    /// @param memo A memo to pass along to the emitted event.
    /// @return rulesetId The ID of the newly launched rulesets.
    /// @return hook The 721 tiers hook that was deployed for the project.
    function launchRulesetsFor(
        uint256 projectId,
        string calldata projectUri,
        JBOmnichain721Config memory deploy721Config,
        JBRulesetConfig[] memory rulesetConfigurations,
        JBTerminalConfig[] calldata terminalConfigurations,
        string calldata memo
    )
        external
        returns (uint256 rulesetId, IJB721TiersHook hook);

    /// @notice Launches new rulesets for a project with a default (empty-tier) 721 hook.
    /// @param projectId The ID of the project to launch the rulesets for.
    /// @param projectUri The project's metadata URI. Pass an empty string to leave it unchanged.
    /// @param rulesetConfigurations The rulesets to launch.
    /// @param terminalConfigurations The terminals to set up for the project.
    /// @param memo A memo to pass along to the emitted event.
    /// @return rulesetId The ID of the newly launched rulesets.
    /// @return hook The 721 tiers hook that was deployed for the project.
    function launchRulesetsFor(
        uint256 projectId,
        string calldata projectUri,
        JBRulesetConfig[] memory rulesetConfigurations,
        JBTerminalConfig[] calldata terminalConfigurations,
        string calldata memo
    )
        external
        returns (uint256 rulesetId, IJB721TiersHook hook);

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

    /// @notice Queues new rulesets for a project with a 721 tiers hook attached.
    /// @dev If `deploy721Config.deployTiersHookConfig.tiersConfig.tiers.length > 0`, a new 721 hook is deployed.
    /// Otherwise, the 721 hook from the latest ruleset is carried forward.
    /// @param projectId The ID of the project to queue the rulesets for.
    /// @param deploy721Config The 721 hook deployment config (hook config + cash-out flag + salt).
    /// @param rulesetConfigurations The rulesets to queue. Custom data hooks are read from each ruleset's metadata.
    /// @param memo A memo to pass along to the emitted event.
    /// @return rulesetId The ID of the newly queued rulesets.
    /// @return hook The 721 tiers hook (newly deployed or carried forward from the previous ruleset).
    function queueRulesetsOf(
        uint256 projectId,
        JBOmnichain721Config memory deploy721Config,
        JBRulesetConfig[] memory rulesetConfigurations,
        string calldata memo
    )
        external
        returns (uint256 rulesetId, IJB721TiersHook hook);

    /// @notice Queues new rulesets for a project with a default (empty-tier) 721 hook.
    /// @param projectId The ID of the project to queue the rulesets for.
    /// @param rulesetConfigurations The rulesets to queue.
    /// @param memo A memo to pass along to the emitted event.
    /// @return rulesetId The ID of the newly queued rulesets.
    /// @return hook The 721 tiers hook carried forward from the previous ruleset.
    function queueRulesetsOf(
        uint256 projectId,
        JBRulesetConfig[] memory rulesetConfigurations,
        string calldata memo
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
