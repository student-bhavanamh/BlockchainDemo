// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/*
  ============================================================
      PHARMACEUTICAL SUPPLY CHAIN TRACKING SMART CONTRACT
      Features:
        - Product Registration
        - Worker Registration (Manufacturer / Distributor / Transporter)
        - Product Movement Status Updates
        - Ownership Transfer
        - Sensor Data Logging (Manual for prototype)
        - Tamper-proof tracking using Blockchain
        - Event-based Observer Pattern (Frontend listening)
  ============================================================
*/

contract SupplyChain {

    // ---------------------- OWNER --------------------------
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "YOU ARE NOT THE OWNER");
        _;
    }

    // ---------------------- IDs ----------------------------
    uint256 private productIdCounter = 0;
    uint256 private workerIdCounter = 0;

    // ---------------------- ENUMS ---------------------------
    enum WorkerType { MANUFACTURER, DISTRIBUTOR, TRANSPORTER }

    // ---------------------- STRUCTS -------------------------

    struct Worker {
        uint256 workerId;
        string name;
        WorkerType role;
        uint256 timestamp;
        address account;
    }

    struct Product {
        uint256 productId;
        string name;
        string description;
        string requiredTemp;
        string mfgDate;
        uint256 timestampCreated;
        uint256 currentOwner; 
    }

    struct Status {
        string location;
        string temperature;
        string humidity;
        string heatIndex;
        uint256 workerId;
        uint256 productId;
        uint256 quantity;
        bool qualityMaintained;
        uint256 timestamp;
    }

    struct SensorData {
        uint256 temp;
        uint256 humidity;
        uint256 heatIndex;
        uint256 timestamp;
        uint256 productId;
    }

    // ---------------------- MAPPINGS ------------------------

    mapping(uint256 => Worker) public workers;
    mapping(uint256 => Product) public products;
    mapping(uint256 => Status[]) public productHistory;
    mapping(uint256 => SensorData[]) public sensorLogs;

    // ---------------------- EVENTS (Observer Pattern) ------------------------

    event WorkerRegistered(uint256 workerId, string name, WorkerType role);
    event ProductAdded(uint256 productId, string name);
    event StatusUpdated(uint256 productId, string location, string temperature);
    event OwnershipTransferred(uint256 productId, uint256 fromWorker, uint256 toWorker);
    event SensorLogged(uint256 productId, uint256 temperature);

    // ---------------------- FUNCTIONS ------------------------

    // 1️⃣ REGISTER WORKER (Manufacturer / Distributor / Transporter)
    function registerWorker(string memory name, WorkerType role) 
        public 
        onlyOwner 
    {
        workers[workerIdCounter] = Worker(
            workerIdCounter,
            name,
            role,
            block.timestamp,
            msg.sender
        );

        emit WorkerRegistered(workerIdCounter, name, role);
        workerIdCounter++;
    }

    // 2️⃣ ADD PRODUCT
    function addProduct(
        string memory name,
        string memory description,
        string memory requiredTemp,
        string memory mfgDate,
        uint256 manufacturerId
    ) 
        public 
        onlyOwner 
    {
        products[productIdCounter] = Product(
            productIdCounter,
            name,
            description,
            requiredTemp,
            mfgDate,
            block.timestamp,
            manufacturerId     // initial owner
        );

        emit ProductAdded(productIdCounter, name);
        productIdCounter++;
    }

    // 3️⃣ UPDATE STATUS (Track Movement)
    function updateStatus(
        uint256 productId,
        uint256 workerId,
        string memory location,
        string memory temperature,
        string memory humidity,
        string memory heatIndex,
        uint256 quantity,
        bool qualityMaintained
    ) 
        public 
    {
        require(productId < productIdCounter, "PRODUCT DOES NOT EXIST");
        require(workerId < workerIdCounter, "WORKER DOES NOT EXIST");

        Status memory s = Status(
            location,
            temperature,
            humidity,
            heatIndex,
            workerId,
            productId,
            quantity,
            qualityMaintained,
            block.timestamp
        );

        productHistory[productId].push(s);

        emit StatusUpdated(productId, location, temperature);
    }

    // 4️⃣ TRANSFER OWNERSHIP
    function transferOwnership(uint256 productId, uint256 newWorkerId) public onlyOwner {
        require(productId < productIdCounter, "INVALID PRODUCT ID");
        require(newWorkerId < workerIdCounter, "INVALID WORKER ID");

        uint256 oldOwner = products[productId].currentOwner;
        products[productId].currentOwner = newWorkerId;

        emit OwnershipTransferred(productId, oldOwner, newWorkerId);
    }

    // 5️⃣ ADD SENSOR DATA (manual entry without IoT)
    function logSensorData(
        uint256 productId,
        uint256 temp,
        uint256 humidity,
        uint256 heatIndex
    ) 
        public 
    {
        require(productId < productIdCounter, "INVALID PRODUCT ID");

        SensorData memory d = SensorData(
            temp,
            humidity,
            heatIndex,
            block.timestamp,
            productId
        );

        sensorLogs[productId].push(d);

        emit SensorLogged(productId, temp);
    }

    // ---------------------- VIEW FUNCTIONS ------------------------

    function getProduct(uint256 productId) public view returns(Product memory) 
    {
        return products[productId];
    }

    function getWorkers() 
        public 
        view 
        returns(Worker[] memory) 
    {
        Worker[] memory allWorkers = new Worker[](workerIdCounter);
        for(uint i = 0; i < workerIdCounter; i++){
            allWorkers[i] = workers[i];
        }
        return allWorkers;
    }

    function getProductHistory(uint256 productId) 
        public 
        view 
        returns(Status[] memory) 
    {
        return productHistory[productId];
    }

    function getSensorData(uint256 productId) 
        public 
        view 
        returns(SensorData[] memory) 
    {
        return sensorLogs[productId];
    }
}
