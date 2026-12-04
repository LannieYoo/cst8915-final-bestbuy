# Best Buy Cloud-Native Store

- **Student Name**: Hye Ran Yoo
- **Student ID**: 041145212
- **Course**: CST8915 Full-stack Cloud-native Development
- **Project**: Final Project, Fall 2026

A demo cloud-native store for Best Buy. Customers place orders, employees fulfill them, and a store manager can see which products bring in the most revenue.

This is a course project. It is not affiliated with Best Buy.

---

## Manager Pitch Video

YouTube: [https://youtu.be/cuUNdOQd2MU](https://youtu.be/cuUNdOQd2MU)

---

## What This Project Does

1. Start from the Algonquin Pet Store (On Steroids) code from Lab 8. I made one main repository and five component repositories.
2. Change the code on my computer: electronics products, and order events for analytics. Test it with Docker.
3. Write the Kubernetes files: one ConfigMap, one Secret, five Deployments and five Services.
4. Create the Azure services: Service Bus, Cosmos DB, Event Hubs, Stream Analytics, Blob Storage and AKS. Before I created them, I checked with the Azure CLI which regions and VM sizes my subscription allows.
5. Test the connections: run the containers on my computer against Service Bus and Cosmos DB, and place one order.
6. Push the five images to Docker Hub and deploy the app to AKS.
7. Add a GitHub Actions pipeline to each of the five components.
8. Check the analytics: place five test orders and compare the result with my own calculation.
9. Extra: add monitoring with a dashboard, an alert and a log query.

```mermaid
%%{init: {"flowchart": {"nodeSpacing": 25, "rankSpacing": 35, "padding": 6, "wrappingWidth": 480}, "themeVariables": {"fontSize": "15px"}}}%%
flowchart TB
    A["<b>1. Start from the starter code</b><br/>1 main repository<br/>5 component repositories"]
    B["<b>2. Change the code</b><br/>electronics products<br/>order events for analytics<br/>test with Docker"]
    C["<b>3. Write the Kubernetes files</b><br/>ConfigMap, Secret<br/>5 Deployments, 5 Services"]
    D["<b>4. Create the Azure services</b><br/>Service Bus, Cosmos DB, Event Hubs<br/>Stream Analytics, Blob Storage, AKS"]
    E["<b>5. Test the connections</b><br/>containers on my computer<br/>Service Bus and Cosmos DB in Azure"]
    F["<b>6. Deploy to AKS</b><br/>5 images on Docker Hub<br/>kubectl apply"]
    G["<b>7. Add CI/CD</b><br/>GitHub Actions in 5 repositories<br/>Build, Test, Release, Deploy"]
    H["<b>8. Check the analytics</b><br/>5 test orders<br/>result = my calculation"]
    I["<b>9. Extra: Monitoring</b><br/>dashboard, alert, logs"]
    A --> B --> C --> D --> E --> F --> G --> H --> I
    classDef local fill:#F3F0FF,stroke:#6741D9,stroke-width:2px,color:#2B1A66
    classDef setup fill:#E3F0FC,stroke:#0078D4,stroke-width:2px,color:#0B2A4A
    classDef run fill:#E5F6EC,stroke:#2B8A3E,stroke-width:2px,color:#0E3B1B
    class A,B,C local
    class D,E,F,G setup
    class H,I run
```

Purple is on my computer. Blue is the setup on Azure and GitHub. Green is the running system.

---

## Architecture

```mermaid
%%{init: {"flowchart": {"nodeSpacing": 40, "rankSpacing": 50, "padding": 10}, "themeVariables": {"fontSize": "18px"}}}%%
flowchart TB
    CU(["<b>Customer</b>"])
    EM(["<b>Employee</b>"])
    subgraph AKS["AKS cluster: bestbuy-aks"]
        SF["<b>store-front</b>"]
        SA["<b>store-admin</b>"]
        PS["<b>product-service</b>"]
        OS["<b>order-service</b>"]
        MS["<b>makeline-service</b>"]
    end
    SB[("<b>Azure Service Bus</b><br/>queue: orders")]
    EH[("<b>Azure Event Hubs</b><br/>order-events")]
    DB[("<b>Azure Cosmos DB for MongoDB</b><br/>orders and their status")]
    ASA["<b>Azure Stream Analytics</b><br/>sales by product<br/>5-minute window"]
    BL[("<b>Azure Blob Storage</b><br/>analytics-results")]
    MA(["<b>Manager</b>"])
    CU --> SF
    EM --> SA
    SF -->|"place order"| OS
    SF -->|"get products"| PS
    SA -->|"get products"| PS
    SA -->|"fetch and complete orders"| MS
    OS -->|"order message"| SB
    SB -->|"receive"| MS
    MS -->|"save and update"| DB
    OS -->|"one event per item"| EH
    EH --> ASA
    ASA --> BL
    BL -->|"result"| MA
    classDef app fill:#F3F0FF,stroke:#6741D9,stroke-width:2px,color:#2B1A66
    classDef managed fill:#E3F0FC,stroke:#0078D4,stroke-width:2px,color:#0B2A4A
    classDef person fill:#E5F6EC,stroke:#2B8A3E,stroke-width:2px,color:#0E3B1B
    class SF,SA,OS,PS,MS app
    class SB,DB,EH,ASA,BL managed
    class CU,EM,MA person
    style AKS fill:#FBFAFF,stroke:#6741D9,stroke-width:2px,color:#2B1A66
```

Purple is my application in AKS. Blue is an Azure managed service. Green is a person. Azure Monitor (Extra) watches the AKS cluster, Service Bus, Event Hubs and Stream Analytics.

### Components

- **store-front**: the web page for customers. They see the products and place orders.
- **store-admin**: the web page for employees. They see the orders and complete them.
- **order-service**: receives an order, puts it in the Service Bus queue, and sends the order events to Event Hubs.
- **product-service**: returns the product list (10 electronics products).
- **makeline-service**: takes orders from the queue, saves them in Cosmos DB, and updates the order status.

### Order flow

1. A customer places an order in store-front.
2. order-service puts the order in the Service Bus queue `orders`. The customer gets the answer right away.
3. When an employee opens store-admin, makeline-service takes the orders from the queue and saves them in Cosmos DB with the status Pending.
4. When the employee completes an order, makeline-service updates the status in Cosmos DB (Pending, Processing, Complete).

The queue is between the two services. If the employee side is not running, the orders wait in the queue and are not lost.

### Analytics flow

1. order-service sends one event for each item in an order to the event hub `order-events`.
2. The Stream Analytics job adds up the units and the revenue for each product in every 5-minute window.
3. The result is saved in the Blob Storage container `analytics-results`, one JSON line per row.

### The store running on AKS

The address bar shows the public IP address of each AKS service.

store-front

![store-front with 10 electronics products](screenshots/store-front.png)

store-admin

![store-admin product list](screenshots/store-admin.png)

### One order through the deployed system

Order 91168: 55-inch 4K Smart TV x 1, Wireless Noise-Cancelling Headphones x 2, 15-inch Laptop x 3 (total 4200).

1. The customer submits the order in store-front.

![store-front: order submitted](screenshots/order-1-submitted.png)

2. The employee opens Orders in store-admin. makeline-service took the waiting orders from the queue and saved them in Cosmos DB. Status 0 means Pending.

![store-admin: orders with status 0](screenshots/order-2-admin-orders.png)

3. The employee completes order 91168.

![store-admin: order 91168 processed](screenshots/order-3-completed.png)

4. In Cosmos DB, the order document now has `"status": 2` (Complete).

![Cosmos DB Data Explorer: order 91168 with status 2](screenshots/order-4-cosmos-db.png)

---

## Azure Service Choices

All Azure resources of this project are in the resource group `cst8915-final-rg`. Only Cosmos DB is in West US 2 (see [Trade-offs](#trade-offs)). The AKS nodes, disks, load balancer and public IP addresses are in the node resource group that AKS creates.

![resource group cst8915-final-rg with its resources, types and locations](screenshots/azure-resource-group.png)

### Azure Kubernetes Service (AKS)

- **What it does here**: runs the five containers.
- **Why**: the project requires AKS. I used the same setup as in Lab 6, Lab 8 and Lab 9: Free tier and 2 nodes of `Standard_D2as_v4`.
- **Why 2 nodes**: the CPU use is about 9% and the memory use is about 25% (see the monitoring dashboard). If one node stops, the other node still runs the app.

### Azure Service Bus (Basic, queue `orders`)

- **What it does here**: the message broker between order-service and makeline-service.
- **Why**: the starter code already supports Azure Service Bus (AMQP 1.0). Only the connection settings change, not the code.
- **Why Basic**: the app needs one queue only. It does not use topics.
- **What I did not choose**: RabbitMQ inside AKS (Lab 8 Task 1). It is an owned backing service, so my team must handle setup, storage, updates and failover.

### Azure Cosmos DB for MongoDB (Serverless)

- **What it does here**: saves the orders and their status.
- **Why**: the starter code already uses the MongoDB driver. Only the connection settings change, not the code.
- **Why Serverless**: 10,000 orders per month is a small workload. Serverless bills only the request units that are used.
- **What I did not choose**: MongoDB inside AKS (Lab 8 Task 1). I would need to manage the storage and the backup myself.

### Azure Event Hubs (Basic, 1 throughput unit)

- **What it does here**: receives the order events for analytics.
- **Why**: Stream Analytics cannot read a Service Bus queue as an input. Its stream inputs are Event Hubs, IoT Hub and Blob Storage.
- Order handling (the queue) and analytics (the stream) are separate. If the analytics side has a problem, the orders still work.

### Azure Stream Analytics (Standard V2, 1/3 streaming unit)

- **What it does here**: calculates the units and revenue for each product every 5 minutes.
- **Why**: one SQL-like query does the work, and there is no server to manage.
- **Why 1/3 streaming unit**: it is the smallest size. About 20,000 events per month is a small load.

### Azure Blob Storage (Standard LRS)

- **What it does here**: stores the analytics result files.
- **Why**: it is a built-in output of Stream Analytics, and it is a low-cost way to store files.

### Azure Monitor (Extra)

- **What it does here**: metric charts, one alert, and the container logs. See [Extra: Monitoring](#extra-monitoring).

### Trade-offs

**Region.** I wanted Cosmos DB in Canada Central with the other services. My subscription cannot create Cosmos DB in Canada Central, so only Cosmos DB is in West US 2. What I get: a managed database. What I lose: the database is in a different region from AKS, so each database call is a little slower. In a real system I would keep them in the same region.

**Analytics cost.** The Stream Analytics job costs money for every hour it runs. It is about 131 CAD per month, which is about 26% of the total. A calculation once a day would be cheaper, but the manager could not see the result within minutes. I chose the near real-time result.

---

## Monthly Cost Estimate

### Assumptions

- **Workload**: 10,000 orders per month. This number is for the estimate only.
- **Region**: Canada Central. Only Cosmos DB is in West US 2.
- **Time**: one month is 730 hours. AKS, Event Hubs and Stream Analytics run all month.
- **Prices**: pay-as-you-go list prices in CAD, before student credits, checked on 2026-12-03.
- **Usage per order**: I measured my test orders on 2026-12-03 and rounded the numbers up.
  - Events: 2 items per order, so 20,000 events per month (my test: 5 orders made 9 events).
  - Service Bus: 5 operations per order, so 50,000 operations per month.
  - Cosmos DB: 100 request units (RU) per order, so 1,000,000 RU per month (my test: 2 orders used 107 RU).
  - Logs: about 19.5 MB per hour, so about 14.2 GB per month (measured for one hour).
- **Not counted**: data transfer between regions and to the internet. It is under 1 GB per month, so the cost is less than 0.10 CAD.

### Cost for each service

| Service | Tier | Region | Usage | Unit price (CAD) | Monthly cost (CAD) |
| --- | --- | --- | --- | --- | ---: |
| AKS control plane | Free | Canada Central | 1 cluster | 0 | 0.00 |
| AKS nodes | `Standard_D2as_v4`, Linux, 2 nodes | Canada Central | 730 hours x 2 | 0.15317 per hour | 223.63 |
| AKS node OS disks | Premium SSD P10 (128 GB), 2 disks | Canada Central | 2 disks | 28.22 per month | 56.44 |
| Load balancer | Standard | Canada Central | 730 hours, up to 5 rules | 0.035787 per hour | 26.12 |
| Public IP addresses | Standard static, 3 addresses | Canada Central | 730 hours x 3 | 0.007157 per hour | 15.67 |
| Service Bus | Basic | Canada Central | 50,000 operations | 0.0716 per million | 0.01 |
| Event Hubs | Basic, 1 throughput unit | Canada Central | 730 hours and 20,000 events | 0.021472 per hour, 0.0401 per million events | 15.68 |
| Stream Analytics | Standard V2, 1/3 streaming unit | Canada Central | 730 hours x 1/3 = 243.3 SU-hours | 0.539246 per SU-hour | 131.22 |
| Blob Storage | Standard LRS, Hot | Canada Central | under 1 GB and about 9,000 writes | 0.0286 per GB, 0.0787 per 10,000 writes | 0.10 |
| Cosmos DB for MongoDB | Serverless | West US 2 | 1,000,000 RU and 1 GB | 0.357875 per million RU, 0.357875 per GB | 0.72 |
| Azure Monitor | Log Analytics pay-as-you-go, 1 metric alert | Canada Central | 14.2 GB minus 5 GB free = 9.2 GB. The alert is in the free range. | 3.95094 per GB | 36.35 |
| **Total** | | | | | **505.94** |

### What the numbers show

- Almost all of the cost is for time, not for orders. The cost that changes with the number of orders (Service Bus, Event Hubs events, Cosmos DB and Blob Storage) is about 1 CAD in total.
- With 10 times more orders (100,000 per month), the total would go up by only a few dollars. With fewer orders, the total is still about 500 CAD.
- The largest items are the AKS nodes (44%), Stream Analytics (26%) and the node disks (11%).
- Ways to lower the cost: use 1 node (about 140 CAD less, but the store stops if that node stops), or collect fewer logs.
- Docker Hub (public images) and GitHub Actions (public repositories) are not Azure services. I use their free plans.

### Pricing sources

- [Azure Retail Prices](https://learn.microsoft.com/en-us/rest/api/cost-management/retail-prices/azure-retail-prices) (the official price list, in CAD)
- [Azure Pricing Calculator](https://azure.microsoft.com/en-ca/pricing/calculator/)
- Pricing pages:
  [AKS](https://azure.microsoft.com/en-ca/pricing/details/kubernetes-service/),
  [Virtual Machines](https://azure.microsoft.com/en-ca/pricing/details/virtual-machines/linux/),
  [Managed Disks](https://azure.microsoft.com/en-ca/pricing/details/managed-disks/),
  [Load Balancer](https://azure.microsoft.com/en-ca/pricing/details/load-balancer/),
  [IP Addresses](https://azure.microsoft.com/en-ca/pricing/details/ip-addresses/),
  [Service Bus](https://azure.microsoft.com/en-ca/pricing/details/service-bus/),
  [Event Hubs](https://azure.microsoft.com/en-ca/pricing/details/event-hubs/),
  [Stream Analytics](https://azure.microsoft.com/en-ca/pricing/details/stream-analytics/),
  [Blob Storage](https://azure.microsoft.com/en-ca/pricing/details/storage/blobs/),
  [Cosmos DB](https://azure.microsoft.com/en-ca/pricing/details/cosmos-db/serverless/),
  [Azure Monitor](https://azure.microsoft.com/en-ca/pricing/details/monitor/)

### Check with the Pricing Calculator

I entered the three largest items in the Azure Pricing Calculator (CAD, Canada Central). The numbers are the same as in the table.

| Item | Calculator settings | Calculator (CAD) | My table (CAD) |
| --- | --- | ---: | ---: |
| AKS nodes | Free tier (No SLA), Linux, D2as v4, 2 VMs x 730 hours, pay as you go | 223.63 | 223.63 |
| AKS node OS disks | Premium SSD P10 (128 GB), 2 disks | 56.44 | 56.44 |
| Stream Analytics | Standard V2, 1/3 streaming unit x 730 hours | 131.22 | 131.22 |

AKS nodes and node disks

![Pricing Calculator for AKS: nodes 223.63 and disks 56.44 CAD per month](screenshots/cost-calculator-aks.png)

Stream Analytics

![Pricing Calculator for Stream Analytics: 131.22 CAD per month](screenshots/cost-calculator-stream-analytics.png)

---

## Business Analytics

### The question

**Which products bring in the most revenue?**

A store manager can use the answer to decide which products to keep in stock and which products to promote.

### The data

The running order-service sends one event for each item in an order. Each event has these fields: `orderRef`, `productId`, `quantity`, `price`, `eventTime`.

### The query

File: [analytics/sales-by-product.sql](analytics/sales-by-product.sql)

```sql
SELECT
    productId,
    SUM(quantity)         AS units,
    SUM(quantity * price) AS revenue,
    System.Timestamp()    AS windowEnd
INTO [sales-output]
FROM [order-events] TIMESTAMP BY eventTime
GROUP BY productId, TumblingWindow(minute, 5)
```

- `TIMESTAMP BY eventTime`: the query uses the time of the order.
- `TumblingWindow(minute, 5)`: 5-minute windows that do not overlap.
- `GROUP BY productId`: one row for each product in each window.

The Stream Analytics job with its input, output and query

![Stream Analytics job: input order-events, output sales-output and the query](screenshots/analytics-stream-analytics-job.png)

### How I know the result is correct

I placed five test orders with known items. I calculated the expected numbers by hand, and then I compared them with the result file.

Test orders (2026-12-03, 18:11 to 18:12 UTC)

| Order | Items | Amount |
| --- | --- | ---: |
| 1 | 55-inch 4K Smart TV x 1, Bluetooth Speaker x 2 | 860 |
| 2 | Wireless Noise-Cancelling Headphones x 1 | 250 |
| 3 | Wireless Mouse x 3, Mechanical Keyboard x 1 | 210 |
| 4 | 55-inch 4K Smart TV x 1, Wireless Noise-Cancelling Headphones x 2 | 1200 |
| 5 | Bluetooth Speaker x 1, USB-C Charger 65 W x 4 | 280 |
| Total | 16 units | 2800 |

Expected numbers and the real result (window end 18:15 UTC)

| productId | Product | Expected units | Expected revenue | Result units | Result revenue |
| --- | --- | ---: | ---: | ---: | ---: |
| 1 | 55-inch 4K Smart TV | 2 | 1400 | 2 | 1400 |
| 2 | Wireless Noise-Cancelling Headphones | 3 | 750 | 3 | 750 |
| 5 | Bluetooth Speaker | 3 | 240 | 3 | 240 |
| 7 | Wireless Mouse | 3 | 90 | 3 | 90 |
| 8 | Mechanical Keyboard | 1 | 120 | 1 | 120 |
| 10 | USB-C Charger 65 W | 4 | 200 | 4 | 200 |
| Total | | 16 | 2800 | 16 | 2800 |

- All six rows match.
- The same numbers show in other places: the order-service logs show 9 events sent, and Stream Analytics shows 9 input events and 6 output rows.
- A second check: order 91168 (TV x 1, headphones x 2, laptop x 3) gave three rows in the 19:25 UTC window: 700, 500 and 3000. These match the order.

Stream Analytics input events (9) and output rows (6)

![Stream Analytics input events and output events](screenshots/analytics-input-output-events.png)

The result file in Blob Storage

![analytics result file with six rows](screenshots/analytics-result.png)

### What the result says

- The TV brings in the most revenue (1400). The charger sells the most units (4).
- If the manager looks only at units, the charger looks like the best product. But the TV brings in 7 times more revenue.

---

## Deployment Instructions

### Azure resources

- **Service Bus namespace** (Basic)
  - Queue `orders`
  - Access policy `sender` on the queue (Send) and `listener` on the namespace (Listen)
- **Cosmos DB for MongoDB account** (Serverless, MongoDB 7.0)
  - Database `orderdb`, collection `orders`
- **Event Hubs namespace** (Basic, 1 throughput unit)
  - Event hub `order-events` with 1 partition
  - Access policy `order-send` (Send) and `asa-listen` (Listen)
- **Storage account** (Standard LRS) with the container `analytics-results`
- **Stream Analytics job** (Standard V2, 1/3 streaming unit)
  - Input `order-events`: the event hub, policy `asa-listen`, JSON
  - Output `sales-output`: the container `analytics-results`, JSON, line separated
  - Query: the content of `analytics/sales-by-product.sql`, then start the job
- **AKS cluster** with 2 nodes

### Steps

1. In `Deployment Files/config-maps.yaml`, change the Service Bus and Cosmos DB names to the names of your resources.
2. Copy `Deployment Files/secrets.example.yaml` to `Deployment Files/secrets.yaml` and fill in the four keys. The `.gitignore` file blocks `secrets.yaml`, so the real keys are not pushed.
3. Connect to the cluster:

```bash
az aks get-credentials --resource-group <resource-group> --name <cluster-name>
```

4. Apply the files in this order:

```bash
kubectl apply -f "Deployment Files/config-maps.yaml"
kubectl apply -f "Deployment Files/secrets.yaml"
kubectl apply -f "Deployment Files/bestbuy-all-in-one.yaml"
kubectl get pods
kubectl get service store-front store-admin
```

5. Open the `EXTERNAL-IP` of `store-front` and of `store-admin` in a browser.

### Result on my AKS cluster

The ConfigMap, the Secret, the five Deployments and the five Services were created. All five pods are Running. `store-front` and `store-admin` have a public IP address.

![kubectl apply, pods and services on AKS](screenshots/aks-deploy-pods-services.png)

### Where the settings are

- **ConfigMap `bestbuy-config`**: the settings that are not secret, such as host names, ports, the queue name and the database name.
- **Secret `bestbuy-secrets`**: four keys. They are the Service Bus sender key, the Service Bus listener key, the Cosmos DB key and the Event Hubs connection string.

---

## Components and CI/CD

| Component | Source code | Docker Hub image | Successful GitHub Actions run |
| --- | --- | --- | --- |
| store-front | [bestbuy-store-front](https://github.com/LannieYoo/bestbuy-store-front) | [lannieyoo/bestbuy-store-front](https://hub.docker.com/r/lannieyoo/bestbuy-store-front) | [Run 47168011997](https://github.com/LannieYoo/bestbuy-store-front/actions/runs/47168011997) |
| store-admin | [bestbuy-store-admin](https://github.com/LannieYoo/bestbuy-store-admin) | [lannieyoo/bestbuy-store-admin](https://hub.docker.com/r/lannieyoo/bestbuy-store-admin) | [Run 47168418099](https://github.com/LannieYoo/bestbuy-store-admin/actions/runs/47168418099) |
| order-service | [bestbuy-order-service](https://github.com/LannieYoo/bestbuy-order-service) | [lannieyoo/bestbuy-order-service](https://hub.docker.com/r/lannieyoo/bestbuy-order-service) | [Run 47168430138](https://github.com/LannieYoo/bestbuy-order-service/actions/runs/47168430138) |
| product-service | [bestbuy-product-service](https://github.com/LannieYoo/bestbuy-product-service) | [lannieyoo/bestbuy-product-service](https://hub.docker.com/r/lannieyoo/bestbuy-product-service) | [Run 47168445327](https://github.com/LannieYoo/bestbuy-product-service/actions/runs/47168445327) |
| makeline-service | [bestbuy-makeline-service](https://github.com/LannieYoo/bestbuy-makeline-service) | [lannieyoo/bestbuy-makeline-service](https://hub.docker.com/r/lannieyoo/bestbuy-makeline-service) | [Run 47168455339](https://github.com/LannieYoo/bestbuy-makeline-service/actions/runs/47168455339) |

### The pipeline

Each component repository has its own workflow file, `.github/workflows/ci_cd.yaml`. A push to `main` starts it.

1. **Build**: builds the image and pushes it to Docker Hub with a test tag.
2. **Test**: runs the test stage. The test steps are the simulated steps from the Lab 9 workflow.
3. **Release**: tags the tested image as `latest` and pushes it.
4. **Deploy**: updates the deployment in AKS with the new image and waits for the rollout.

- Each repository has three secrets (`DOCKER_USERNAME`, `DOCKER_PASSWORD`, `KUBE_CONFIG_DATA`) and three variables (`DOCKER_IMAGE_NAME`, `DEPLOYMENT_NAME`, `CONTAINER_NAME`).
- A change in one component builds and deploys only that component.

The successful run of the store-front pipeline

![GitHub Actions run with Build, Test, Release and Deploy all successful](screenshots/cicd-actions-run.png)

### The pipeline with a real change

To check the whole pipeline, I made one small change in store-front and pushed it.

1. **Change**: in `src/components/TopNav.vue`, the menu text `Products` became `Shop Electronics` (commit [`29674c7`](https://github.com/LannieYoo/bestbuy-store-front/commit/29674c7)).
2. **Run**: the push started the workflow. Build, Test, Release and Deploy all passed in 1 minute 30 seconds.
3. **Result**: AKS started a new store-front pod with the new image. After a page refresh, the store shows the new menu text. I did not run any command by hand.

The run started by the change

![GitHub Actions run for the menu change, all four jobs successful](screenshots/cicd-change-actions-run.png)

The store after the run, with the menu **Shop Electronics**

![store-front on AKS showing the new menu text Shop Electronics](screenshots/cicd-change-store-front.png)

---

## Starter Code and My Changes

### Starter code I reused

- The five components of the Algonquin Pet Store (On Steroids) from Lab 8: [ramymohamed10/26F_CST8915_Lab8](https://github.com/ramymohamed10/26F_CST8915_Lab8)
- The GitHub Actions workflow file from Lab 9: [ramymohamed10/26F_Lab9_CST8915](https://github.com/ramymohamed10/26F_Lab9_CST8915)
- The first commit of each component repository is the starter code with no changes.
- I did not use ai-service, virtual-customer and virtual-worker.

### What I built or changed

- **order-service**: added the code that sends order events to Azure Event Hubs (`plugins/eventhub.js`, `routes/root.js`). If the events fail, the order still works.
- **product-service**: replaced the 10 pet products with 10 electronics products (`src/data.rs`).
- **store-front and store-admin**: added 10 pictures for the electronics products.
- **store-front**: changed the menu text `Products` to `Shop Electronics`, to test the pipeline.
- **store-front**: changed the menu text `Cart` to `My Cart` in the pitch video, to show the pipeline in action (commit [`fcf93f9`](https://github.com/LannieYoo/bestbuy-store-front/commit/fcf93f9), [run 47229513723](https://github.com/LannieYoo/bestbuy-store-front/actions/runs/47229513723)).
- **Deployment Files**: removed the RabbitMQ and MongoDB StatefulSets and connected the app to Azure Service Bus and Cosmos DB. Moved the settings into a ConfigMap and a Secret.
- **Workflows**: used the Lab 9 workflow in the five component repositories. I changed only a variable name and some comments.
- **Analytics**: the Stream Analytics query, input and output.

---

## Troubleshooting

### Cosmos DB could not be created in Canada Central

- **The challenge**: I wanted all services in Canada Central. But my student subscription allows only some regions, and not every service works in every allowed region.
- **What I tried**: before I created anything, I checked each service. For Cosmos DB, I ran `az cosmosdb locations list` to see which regions my subscription can use.
- **What the result told me**: Canada Central was False and West US 2 was True. So I put only Cosmos DB in West US 2. Checking first saved me from creating the resources twice.

![Cosmos DB regions for my subscription](screenshots/troubleshooting-cosmos-regions.png)

### The analytics result container was empty

- **The challenge**: a few minutes after the test orders, the container `analytics-results` was still empty.
- **What I tried**: before changing any setting, I checked the job status (Running) and the window times. The orders were at 18:11 to 18:12 UTC, and the 5-minute window closed at 18:15.
- **What the result told me**: the file appeared at 18:15:07. The result comes only after the window closes. It was not a configuration problem.

---

## Extra: Monitoring

This part is not required by the project. I applied the monitoring topic from Lecture 11 to this system.

### Dashboard

The portal dashboard `bestbuy-monitoring` has four charts.

- Service Bus: the number of messages waiting in the queue `orders`
- Event Hubs: incoming events
- Stream Analytics: input events and output rows
- AKS: CPU and memory use of the nodes

![dashboard with four charts](screenshots/monitoring-dashboard.png)

### Alert

- The rule `orders-queue-backlog` sends an email when more than 3 messages wait in the queue `orders`. It checks every minute.
- Meaning: orders are coming in, but no employee is looking at them.
- Test: I used the five test orders from Business Analytics (18:11 UTC). Nobody opened store-admin, so they waited in the queue and the value went to 5. I created the rule at 18:28 UTC, and the alert fired at 18:30 UTC, within 2 minutes.

![the fired alert in the Azure portal](screenshots/monitoring-alert-fired.png)

![the alert email](screenshots/monitoring-alert-email.png)

- Then I opened the Orders page in store-admin. makeline-service took the 5 orders from the queue and saved them in Cosmos DB. The queue went back to 0, and the alert was resolved at 19:06 UTC. A second email came.

![the resolved alert email](screenshots/monitoring-alert-resolved-email.png)

![the alert shown as Resolved in the Azure portal](screenshots/monitoring-alert-resolved-portal.png)

- The fire time in the portal is my local time (1:30 PM Eastern = 18:30 UTC).

The queue during the test, in my local time (UTC-5): it went up to 5 at 1:10 PM and went back to 0 at 2:00 PM, when I opened the Orders page in store-admin. The two small peaks before 1 PM are two earlier single test orders. They left the queue when I opened the Orders page in store-admin.

![queue length going up to 5 and back to 0](screenshots/monitoring-queue-up-and-down.png)

### Logs

I searched the AKS container logs for the path of an order.

- order-service: `Order events sent to Event Hubs`
- makeline-service: `message received`, then `Inserted 1 documents into database`, then `Matched 1 documents and updated 1 documents.`

The query in Log Analytics (table `ContainerLogV2`)

```kusto
ContainerLogV2
| where TimeGenerated > ago(24h)
| where ContainerName in ("order-service", "makeline-service")
| where LogMessage has_any ("Order events sent", "message received", "Inserted", "Matched")
| project TimeGenerated, ContainerName, LogMessage
| order by TimeGenerated asc
```

![log query result with nine rows](screenshots/monitoring-logs.png)

### What I did not do

- Traces. They need changes in the application code.

---

## Use of AI Tools

| AI tool | What I used it for |
| --- | --- |
| Claude | README writing · video editing |

I checked and tested the results myself.

Reference: Anthropic. (2026). *Claude* [Large language model]. https://claude.ai
