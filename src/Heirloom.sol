// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IERC20 {
    function transfer(address to, uint256 amount) external returns (bool);
    function transferFrom(address from, address to, uint256 amount) external returns (bool);
    function balanceOf(address account) external view returns (uint256);
}

/// @title Heirloom
/// @notice Inheritance vaults for tokenized stocks on Base.
/// @dev If a tokenized stock holder dies or loses their keys, the stocks are
/// gone forever because a wallet has no probate. Heirloom gives the wallet
/// one: the owner names an heir and checks in with a heartbeat. If the owner
/// goes silent past the heartbeat deadline plus a grace period, the vault
/// releases to the heir.
///
/// The heir does nothing. Release is permissionless: after the deadline plus
/// grace, anyone can call release and the contract sends everything only to
/// the heir address. A keeper watches vaults and triggers release
/// automatically, so in practice it just arrives in the heir wallet. The
/// heir never needs to know Heirloom exists, or that the family held crypto.
///
/// Defaults: check in every 6 months, then 30 days of grace after a missed
/// deadline to rescue the vault with one heartbeat before any release can
/// happen. Short timers exist only so a demo can show a full release live.
///
/// For a young heir, the owner can name a guardian and an unlock date. If
/// release happens before the unlock date, funds wait in escrow inside this
/// contract. The heir can withdraw from escrow only with guardian approval,
/// or alone once the unlock date passes.
///
/// Honest limit: inactivity is the trigger, not a death certificate. A living
/// owner who forgets to check in for 6 months, then ignores the full 30 day
/// grace window, loses the vault. Reminders matter.
contract Heirloom {
    uint64 public constant DEFAULT_GRACE_PERIOD = 30 days;
    uint64 public constant DEFAULT_HEARTBEAT_INTERVAL = 180 days;

    struct Vault {
        address owner;
        address heir;
        address guardian;
        uint64 heartbeatInterval;
        uint64 gracePeriod;
        uint64 lastHeartbeat;
        uint64 unlockDate;
        bool released;
        bool closed;
        bool guardianApproved;
    }

    uint256 public nextVaultId = 1;

    mapping(uint256 => Vault) private _vaults;
    mapping(uint256 => address[]) private _vaultTokens;
    mapping(uint256 => mapping(address => uint256)) private _balances;
    mapping(uint256 => mapping(address => uint256)) private _escrow;
    mapping(uint256 => mapping(address => bool)) private _tokenListed;
    mapping(address => uint256[]) private _vaultsOfOwner;
    mapping(address => uint256[]) private _vaultsOfHeir;

    uint256 private _lock = 1;

    event VaultCreated(
        uint256 indexed vaultId,
        address indexed owner,
        address indexed heir,
        address guardian,
        uint64 heartbeatInterval,
        uint64 gracePeriod,
        uint64 unlockDate
    );
    event Deposited(uint256 indexed vaultId, address indexed token, uint256 amount);
    event Withdrawn(uint256 indexed vaultId, address indexed token, uint256 amount);
    event Heartbeat(uint256 indexed vaultId, uint64 at, uint64 nextDeadline);
    event HeirUpdated(uint256 indexed vaultId, address indexed oldHeir, address indexed newHeir);
    event GuardianUpdated(uint256 indexed vaultId, address indexed guardian, uint64 unlockDate);
    event VaultClosed(uint256 indexed vaultId);
    event Released(uint256 indexed vaultId, address indexed heir, address indexed releasedBy, bool toEscrow);
    event GuardianApproved(uint256 indexed vaultId, address indexed guardian);
    event EscrowWithdrawn(uint256 indexed vaultId, address indexed heir, address indexed token, uint256 amount);

    error VaultNotFound();
    error NotOwner();
    error NotHeir();
    error NotGuardian();
    error ZeroAddress();
    error ZeroInterval();
    error ZeroAmount();
    error AlreadyReleased();
    error AlreadyClosed();
    error ReleaseTooEarly(uint64 releasableAt);
    error ReleaseWindowOpen();
    error NotReleased();
    error GuardianApprovalNeeded();
    error InsufficientBalance();
    error TransferFailed();
    error Reentrant();

    modifier nonReentrant() {
        if (_lock != 1) revert Reentrant();
        _lock = 2;
        _;
        _lock = 1;
    }

    /// @notice Create a vault with the real defaults: check in every
    /// 6 months, 30 days of grace after a missed deadline.
    function createVaultWithDefaults(address heir) external returns (uint256 vaultId) {
        return _create(heir, address(0), DEFAULT_HEARTBEAT_INTERVAL, DEFAULT_GRACE_PERIOD, 0);
    }

    function createVault(address heir, uint64 heartbeatInterval, uint64 gracePeriod)
        external
        returns (uint256 vaultId)
    {
        return _create(heir, address(0), heartbeatInterval, gracePeriod, 0);
    }

    /// @notice Create a vault for a young heir: guardian co-approval is
    /// needed for escrow withdrawals until unlockDate.
    function createVaultWithGuardian(
        address heir,
        address guardian,
        uint64 heartbeatInterval,
        uint64 gracePeriod,
        uint64 unlockDate
    ) external returns (uint256 vaultId) {
        if (guardian == address(0)) revert ZeroAddress();
        return _create(heir, guardian, heartbeatInterval, gracePeriod, unlockDate);
    }

    function _create(address heir, address guardian, uint64 heartbeatInterval, uint64 gracePeriod, uint64 unlockDate)
        internal
        returns (uint256 vaultId)
    {
        if (heir == address(0)) revert ZeroAddress();
        if (heartbeatInterval == 0) revert ZeroInterval();
        vaultId = nextVaultId++;
        _vaults[vaultId] = Vault({
            owner: msg.sender,
            heir: heir,
            guardian: guardian,
            heartbeatInterval: heartbeatInterval,
            gracePeriod: gracePeriod,
            lastHeartbeat: uint64(block.timestamp),
            unlockDate: unlockDate,
            released: false,
            closed: false,
            guardianApproved: false
        });
        _vaultsOfOwner[msg.sender].push(vaultId);
        _vaultsOfHeir[heir].push(vaultId);
        emit VaultCreated(vaultId, msg.sender, heir, guardian, heartbeatInterval, gracePeriod, unlockDate);
    }

    function deposit(uint256 vaultId, address token, uint256 amount) external nonReentrant {
        Vault storage v = _ownerVault(vaultId);
        _requireBeforeRelease(v);
        if (token == address(0)) revert ZeroAddress();
        if (amount == 0) revert ZeroAmount();
        if (!_tokenListed[vaultId][token]) {
            _tokenListed[vaultId][token] = true;
            _vaultTokens[vaultId].push(token);
        }
        _balances[vaultId][token] += amount;
        if (!IERC20(token).transferFrom(msg.sender, address(this), amount)) revert TransferFailed();
        emit Deposited(vaultId, token, amount);
    }

    function heartbeat(uint256 vaultId) external {
        Vault storage v = _ownerVault(vaultId);
        _requireBeforeRelease(v);
        v.lastHeartbeat = uint64(block.timestamp);
        emit Heartbeat(vaultId, v.lastHeartbeat, deadline(vaultId));
    }

    function withdraw(uint256 vaultId, address token, uint256 amount) external nonReentrant {
        Vault storage v = _ownerVault(vaultId);
        _requireBeforeRelease(v);
        if (amount == 0) revert ZeroAmount();
        if (_balances[vaultId][token] < amount) revert InsufficientBalance();
        _balances[vaultId][token] -= amount;
        if (!IERC20(token).transfer(msg.sender, amount)) revert TransferFailed();
        emit Withdrawn(vaultId, token, amount);
    }

    function updateHeir(uint256 vaultId, address newHeir) external {
        Vault storage v = _ownerVault(vaultId);
        _requireBeforeRelease(v);
        if (newHeir == address(0)) revert ZeroAddress();
        address oldHeir = v.heir;
        v.heir = newHeir;
        _vaultsOfHeir[newHeir].push(vaultId);
        emit HeirUpdated(vaultId, oldHeir, newHeir);
    }

    function updateGuardian(uint256 vaultId, address guardian, uint64 unlockDate) external {
        Vault storage v = _ownerVault(vaultId);
        _requireBeforeRelease(v);
        v.guardian = guardian;
        v.unlockDate = unlockDate;
        emit GuardianUpdated(vaultId, guardian, unlockDate);
    }

    /// @notice Owner closes the vault and takes everything back.
    function closeVault(uint256 vaultId) external nonReentrant {
        Vault storage v = _ownerVault(vaultId);
        _requireBeforeRelease(v);
        v.closed = true;
        address[] memory tokens = _vaultTokens[vaultId];
        for (uint256 i = 0; i < tokens.length; i++) {
            uint256 amount = _balances[vaultId][tokens[i]];
            if (amount > 0) {
                _balances[vaultId][tokens[i]] = 0;
                if (!IERC20(tokens[i]).transfer(msg.sender, amount)) revert TransferFailed();
                emit Withdrawn(vaultId, tokens[i], amount);
            }
        }
        emit VaultClosed(vaultId);
    }

    /// @notice Permissionless release. Anyone can call this after the
    /// deadline plus grace. Funds can only go to the heir, or into heir
    /// escrow when a guardian lock is still active. The caller gains nothing.
    function release(uint256 vaultId) external nonReentrant {
        Vault storage v = _vault(vaultId);
        if (v.released) revert AlreadyReleased();
        if (v.closed) revert AlreadyClosed();
        uint64 at = releasableAt(vaultId);
        if (block.timestamp < at) revert ReleaseTooEarly(at);
        v.released = true;
        bool toEscrow = v.guardian != address(0) && block.timestamp < v.unlockDate;
        address[] memory tokens = _vaultTokens[vaultId];
        for (uint256 i = 0; i < tokens.length; i++) {
            uint256 amount = _balances[vaultId][tokens[i]];
            if (amount > 0) {
                _balances[vaultId][tokens[i]] = 0;
                if (toEscrow) {
                    _escrow[vaultId][tokens[i]] += amount;
                } else if (!IERC20(tokens[i]).transfer(v.heir, amount)) {
                    revert TransferFailed();
                }
            }
        }
        emit Released(vaultId, v.heir, msg.sender, toEscrow);
    }

    /// @notice Guardian approves the heir taking escrowed funds early.
    function guardianApprove(uint256 vaultId) external {
        Vault storage v = _vault(vaultId);
        if (!v.released) revert NotReleased();
        if (msg.sender != v.guardian) revert NotGuardian();
        v.guardianApproved = true;
        emit GuardianApproved(vaultId, msg.sender);
    }

    /// @notice Heir withdraws escrowed funds. Needs guardian approval while
    /// the unlock date is still ahead. Free alone after the unlock date.
    function withdrawEscrow(uint256 vaultId, address token) external nonReentrant {
        Vault storage v = _vault(vaultId);
        if (!v.released) revert NotReleased();
        if (msg.sender != v.heir) revert NotHeir();
        if (v.guardian != address(0) && block.timestamp < v.unlockDate && !v.guardianApproved) {
            revert GuardianApprovalNeeded();
        }
        uint256 amount = _escrow[vaultId][token];
        if (amount == 0) revert InsufficientBalance();
        _escrow[vaultId][token] = 0;
        if (!IERC20(token).transfer(msg.sender, amount)) revert TransferFailed();
        emit EscrowWithdrawn(vaultId, msg.sender, token, amount);
    }

    // Views

    function getVault(uint256 vaultId)
        external
        view
        returns (
            address owner,
            address heir,
            address guardian,
            uint64 heartbeatInterval,
            uint64 gracePeriod,
            uint64 lastHeartbeat,
            uint64 unlockDate,
            bool released,
            bool closed,
            bool guardianApproved
        )
    {
        Vault storage v = _vault(vaultId);
        return (
            v.owner,
            v.heir,
            v.guardian,
            v.heartbeatInterval,
            v.gracePeriod,
            v.lastHeartbeat,
            v.unlockDate,
            v.released,
            v.closed,
            v.guardianApproved
        );
    }

    function deadline(uint256 vaultId) public view returns (uint64) {
        Vault storage v = _vault(vaultId);
        return v.lastHeartbeat + v.heartbeatInterval;
    }

    function releasableAt(uint256 vaultId) public view returns (uint64) {
        Vault storage v = _vault(vaultId);
        return v.lastHeartbeat + v.heartbeatInterval + v.gracePeriod;
    }

    function isReleasable(uint256 vaultId) external view returns (bool) {
        Vault storage v = _vault(vaultId);
        return !v.released && !v.closed && block.timestamp >= releasableAt(vaultId);
    }

    /// @notice 0 active, 1 in grace, 2 releasable, 3 released, 4 closed.
    function status(uint256 vaultId) external view returns (uint8) {
        Vault storage v = _vault(vaultId);
        if (v.closed) return 4;
        if (v.released) return 3;
        if (block.timestamp >= releasableAt(vaultId)) return 2;
        if (block.timestamp >= deadline(vaultId)) return 1;
        return 0;
    }

    function vaultTokens(uint256 vaultId) external view returns (address[] memory) {
        _vault(vaultId);
        return _vaultTokens[vaultId];
    }

    function balanceOf(uint256 vaultId, address token) external view returns (uint256) {
        return _balances[vaultId][token];
    }

    function escrowOf(uint256 vaultId, address token) external view returns (uint256) {
        return _escrow[vaultId][token];
    }

    function vaultsOfOwner(address owner) external view returns (uint256[] memory) {
        return _vaultsOfOwner[owner];
    }

    function vaultsOfHeir(address heir) external view returns (uint256[] memory) {
        return _vaultsOfHeir[heir];
    }

    // Internals

    function _vault(uint256 vaultId) internal view returns (Vault storage v) {
        v = _vaults[vaultId];
        if (v.owner == address(0)) revert VaultNotFound();
    }

    function _ownerVault(uint256 vaultId) internal view returns (Vault storage v) {
        v = _vault(vaultId);
        if (v.released) revert AlreadyReleased();
        if (v.closed) revert AlreadyClosed();
        if (msg.sender != v.owner) revert NotOwner();
    }

    function _requireBeforeRelease(Vault storage v) internal view {
        if (block.timestamp >= v.lastHeartbeat + v.heartbeatInterval + v.gracePeriod) {
            revert ReleaseWindowOpen();
        }
    }
}
