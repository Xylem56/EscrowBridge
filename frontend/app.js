import { ethers } from "https://cdn.jsdelivr.net/npm/ethers@5.7.2/dist/ethers.esm.min.js";

const CONTRACT_ADDRESS = "0x3f1b894BD432c05BE64928D7796363e233F7213d";
const CONTRACT_ABI = [
    {
        "type": "receive",
        "stateMutability": "payable"
    },
    {
        "type": "function",
        "name": "approveSeller",
        "inputs": [
            {
                "name": "_escrowId",
                "type": "uint256",
                "internalType": "uint256"
            }
        ],
        "outputs": [],
        "stateMutability": "nonpayable"
    },
    {
        "type": "function",
        "name": "createEscrow",
        "inputs": [
            {
                "name": "_seller",
                "type": "address",
                "internalType": "address"
            },
            {
                "name": "_arbiter",
                "type": "address",
                "internalType": "address"
            },
            {
                "name": "_token",
                "type": "address",
                "internalType": "address"
            },
            {
                "name": "_amount",
                "type": "uint256",
                "internalType": "uint256"
            },
            {
                "name": "_duration",
                "type": "uint256",
                "internalType": "uint256"
            }
        ],
        "outputs": [
            {
                "name": "",
                "type": "uint256",
                "internalType": "uint256"
            }
        ],
        "stateMutability": "payable"
    },
    {
        "type": "function",
        "name": "escrowCount",
        "inputs": [],
        "outputs": [
            {
                "name": "",
                "type": "uint256",
                "internalType": "uint256"
            }
        ],
        "stateMutability": "view"
    },
    {
        "type": "function",
        "name": "escrows",
        "inputs": [
            {
                "name": "",
                "type": "uint256",
                "internalType": "uint256"
            }
        ],
        "outputs": [
            {
                "name": "buyer",
                "type": "address",
                "internalType": "address"
            },
            {
                "name": "seller",
                "type": "address",
                "internalType": "address"
            },
            {
                "name": "arbiter",
                "type": "address",
                "internalType": "address"
            },
            {
                "name": "token",
                "type": "address",
                "internalType": "contract IERC20"
            },
            {
                "name": "amount",
                "type": "uint256",
                "internalType": "uint256"
            },
            {
                "name": "deadline",
                "type": "uint256",
                "internalType": "uint256"
            },
            {
                "name": "isConfirmed",
                "type": "bool",
                "internalType": "bool"
            },
            {
                "name": "status",
                "type": "uint8",
                "internalType": "enum EscrowWithArbitrator.EscrowStatus"
            },
            {
                "name": "released",
                "type": "bool",
                "internalType": "bool"
            }
        ],
        "stateMutability": "view"
    },
    {
        "type": "function",
        "name": "markDelivered",
        "inputs": [
            {
                "name": "_escrowId",
                "type": "uint256",
                "internalType": "uint256"
            }
        ],
        "outputs": [],
        "stateMutability": "nonpayable"
    },
    {
        "type": "function",
        "name": "raiseDispute",
        "inputs": [
            {
                "name": "_escrowId",
                "type": "uint256",
                "internalType": "uint256"
            }
        ],
        "outputs": [],
        "stateMutability": "nonpayable"
    },
    {
        "type": "function",
        "name": "refundBuyer",
        "inputs": [
            {
                "name": "_escrowId",
                "type": "uint256",
                "internalType": "uint256"
            }
        ],
        "outputs": [],
        "stateMutability": "nonpayable"
    },
    {
        "type": "function",
        "name": "releaseFunds",
        "inputs": [
            {
                "name": "_escrowId",
                "type": "uint256",
                "internalType": "uint256"
            }
        ],
        "outputs": [],
        "stateMutability": "nonpayable"
    },
    {
        "type": "function",
        "name": "timeoutRefund",
        "inputs": [
            {
                "name": "_escrowId",
                "type": "uint256",
                "internalType": "uint256"
            }
        ],
        "outputs": [],
        "stateMutability": "nonpayable"
    },
    {
        "type": "event",
        "name": "Cancelled",
        "inputs": [
            {
                "name": "escrowId",
                "type": "uint256",
                "indexed": true,
                "internalType": "uint256"
            },
            {
                "name": "buyer",
                "type": "address",
                "indexed": false,
                "internalType": "address"
            }
        ],
        "anonymous": false
    },
    {
        "type": "event",
        "name": "Completed",
        "inputs": [
            {
                "name": "escrowId",
                "type": "uint256",
                "indexed": true,
                "internalType": "uint256"
            },
            {
                "name": "seller",
                "type": "address",
                "indexed": false,
                "internalType": "address"
            }
        ],
        "anonymous": false
    },
    {
        "type": "event",
        "name": "Delivered",
        "inputs": [
            {
                "name": "escrowId",
                "type": "uint256",
                "indexed": true,
                "internalType": "uint256"
            }
        ],
        "anonymous": false
    },
    {
        "type": "event",
        "name": "Disputed",
        "inputs": [
            {
                "name": "escrowId",
                "type": "uint256",
                "indexed": true,
                "internalType": "uint256"
            }
        ],
        "anonymous": false
    },
    {
        "type": "event",
        "name": "EscrowCreated",
        "inputs": [
            {
                "name": "escrowId",
                "type": "uint256",
                "indexed": true,
                "internalType": "uint256"
            },
            {
                "name": "buyer",
                "type": "address",
                "indexed": false,
                "internalType": "address"
            },
            {
                "name": "seller",
                "type": "address",
                "indexed": false,
                "internalType": "address"
            },
            {
                "name": "token",
                "type": "address",
                "indexed": false,
                "internalType": "address"
            },
            {
                "name": "amount",
                "type": "uint256",
                "indexed": false,
                "internalType": "uint256"
            },
            {
                "name": "deadline",
                "type": "uint256",
                "indexed": false,
                "internalType": "uint256"
            }
        ],
        "anonymous": false
    },
    {
        "type": "event",
        "name": "FundsReleased",
        "inputs": [
            {
                "name": "escrowId",
                "type": "uint256",
                "indexed": true,
                "internalType": "uint256"
            },
            {
                "name": "seller",
                "type": "address",
                "indexed": false,
                "internalType": "address"
            }
        ],
        "anonymous": false
    },
    {
        "type": "event",
        "name": "Resolved",
        "inputs": [
            {
                "name": "escrowId",
                "type": "uint256",
                "indexed": true,
                "internalType": "uint256"
            },
            {
                "name": "winner",
                "type": "address",
                "indexed": false,
                "internalType": "address"
            }
        ],
        "anonymous": false
    }
];

let provider, signer, contract;

// 🔗 Connect wallet
async function connectWallet() {
    try {
        if (!window.ethereum) {
            alert("MetaMask not detected!");
            return;
        }
        provider = new ethers.providers.Web3Provider(window.ethereum);
        signer = provider.getSigner();
        contract = new ethers.Contract(CONTRACT_ADDRESS, CONTRACT_ABI, signer);

        const accounts = await provider.send("eth_requestAccounts", []);
        const account = accounts[0];

        document.getElementById("connectWallet").innerText =
            account.substring(0, 6) + "..." + account.slice(-4);

        console.log("Connected:", account);
    } catch (error) {
        console.error("Wallet connection failed:", error);
    }
}

// ✅ Create Escrow
async function createEscrow() {
    try {
        const seller = document.getElementById("sellerAddress").value;
        const arbiter = document.getElementById("arbiterAddress").value;
        const amountEth = document.getElementById("amountEth").value;
        const duration = document.getElementById("durationSeconds").value;

        if (!seller || !arbiter || !amountEth || !duration) {
            alert("Please fill in all fields.");
            return;
        }
        
        const token = "0x0000000000000000000000000000000000000000";
        const amount = ethers.utils.parseEther(amountEth);

        const tx = await contract.createEscrow(
            seller,
            arbiter,
            token,
            amount,
            duration,
            { value: amount }
        );
        await tx.wait();
        alert("✅ Escrow created!");
    } catch (error) {
        console.error(error);
        alert("❌ Failed to create escrow");
    }
}

// ✅ Other functions using a single Escrow ID input
async function releaseFunds() {
    try {
        const escrowId = document.getElementById("escrowIdInput").value;
        if (!escrowId) {
            alert("Please enter an Escrow ID.");
            return;
        }
        const tx = await contract.releaseFunds(escrowId);
        await tx.wait();
        alert("✅ Funds released!");
    } catch (error) {
        console.error(error);
        alert("❌ Release failed");
    }
}

async function refundBuyer() {
    try {
        const escrowId = document.getElementById("escrowIdInput").value;
        if (!escrowId) {
            alert("Please enter an Escrow ID.");
            return;
        }
        const tx = await contract.refundBuyer(escrowId);
        await tx.wait();
        alert("✅ Buyer refunded!");
    } catch (error) {
        console.error(error);
        alert("❌ Refund failed");
    }
}

async function markDelivered() {
    try {
        const escrowId = document.getElementById("escrowIdInput").value;
        if (!escrowId) {
            alert("Please enter an Escrow ID.");
            return;
        }
        const tx = await contract.markDelivered(escrowId);
        await tx.wait();
        alert("✅ Delivery marked!");
    } catch (error) {
        console.error(error);
        alert("❌ Failed to mark delivery");
    }
}

async function raiseDispute() {
    try {
        const escrowId = document.getElementById("escrowIdInput").value;
        if (!escrowId) {
            alert("Please enter an Escrow ID.");
            return;
        }
        const tx = await contract.raiseDispute(escrowId);
        await tx.wait();
        alert("⚠️ Dispute raised!");
    } catch (error) {
        console.error(error);
        alert("❌ Could not raise dispute");
    }
}

async function approveSeller() {
    try {
        const escrowId = document.getElementById("escrowIdInput").value;
        if (!escrowId) {
            alert("Please enter an Escrow ID.");
            return;
        }
        const tx = await contract.approveSeller(escrowId);
        await tx.wait();
        alert("✅ Seller approved!");
    } catch (error) {
        console.error(error);
        alert("❌ Approval failed");
    }
}

async function timeoutRefund() {
    try {
        const escrowId = document.getElementById("escrowIdInput").value;
        if (!escrowId) {
            alert("Please enter an Escrow ID.");
            return;
        }
        const tx = await contract.timeoutRefund(escrowId);
        await tx.wait();
        alert("⏰ Timeout refund executed!");
    } catch (error) {
        console.error(error);
        alert("❌ Timeout refund failed");
    }
}

// 🔗 Hook buttons
document.getElementById("connectWallet").onclick = connectWallet;
document.getElementById("createEscrowBtn").onclick = createEscrow;
document.getElementById("releaseBtn").onclick = releaseFunds;
document.getElementById("refundBtn").onclick = refundBuyer;
document.getElementById("confirmBtn").onclick = markDelivered;
document.getElementById("disputeBtn").onclick = raiseDispute;
document.getElementById("approveSellerBtn").onclick = approveSeller;
document.getElementById("timeoutBtn").onclick = timeoutRefund;