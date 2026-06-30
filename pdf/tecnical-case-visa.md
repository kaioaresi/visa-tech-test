# Technical Case: Senior Data Reliability Engineer
## DataWave Industries — SQL Federation Architecture Case

---

## 1. Introduction

[cite_start]DataWave Industries is a mid-size global logistics and supply-chain company undergoing a major modernization of its data platform[cite: 4]. [cite_start]For the last decade, the company relied on an on-premises Hadoop-era cluster, which has reached its limits as the business expanded into new markets and exponentially increased the tracking of shipments[cite: 5].

### Current On-Premise Challenges
[cite_start]The legacy cluster currently struggles with[cite: 6]:
* [cite_start]**Limited scalability** [cite: 7]
* [cite_start]**Performance bottlenecks** [cite: 7]
* [cite_start]**Frequent availability issues** [cite: 8]
* [cite_start]**High operational overhead** [cite: 8]

> [cite_start]**The Goal:** To enable advanced analytics, real-time decisioning, and future AI/ML capabilities, DataWave leadership approved the migration of their analytical platform to the cloud[cite: 9]. [cite_start]The first foundational step in this transformation is to build a **SQL Federation Layer**, which unifies access to disparate data sources through a single query engine[cite: 10].

[cite_start]This technical case evaluates your ability to design, implement, document, and deliver this SQL federation architecture using modern DevOps and Reliability Engineering principles[cite: 11].

---

## 2. Your Assignment

[cite_start]You must implement the SQL Federation Architecture (as per the provided diagram) using **Docker Compose**, simulating the main components locally[cite: 13].

### Architectural Components Defined
[cite_start]Based on the provided design diagram, your environment must map out the following workflow[cite: 14]:
* [cite_start]**Sources:** DB1, DB2, DB3 [cite: 15, 20, 22, 24]
* [cite_start]**Core Federation Engine:** Trino [cite: 21]
* [cite_start]**Security & Access Control:** Apache Ranger *(Sync policies)* [cite: 16, 19]
* [cite_start]**Identity & Authentication:** SSO *(Sync users & groups)* [cite: 17, 18]
* [cite_start]**Audit Logging Sink:** Elasticsearch [cite: 23, 25]
* [cite_start]**Consumption Layer:** Metabase `->` Business Dashboards / Employees [cite: 26, 27, 28]

### Architecture Requirements
[cite_start]Your local proof-of-concept must include[cite: 29, 31]:
* [cite_start]**A SQL federation engine** (e.g., Trino, Presto, or similar) [cite: 33]
    * [cite_start]At least two data source connectors, such as: **PostgreSQL**, **MySQL**, or **MinIO/S3** *(optional but preferred)* [cite: 34, 35, 36, 37]
    * [cite_start]A metadata/catalog layer if required by your chosen engine [cite: 38]
    * [cite_start]A UI or simple API endpoint to demonstrate query execution (can be a BI tool, such as Metabase as well) [cite: 39]
* [cite_start]**A containerized environment** orchestrated entirely via Docker Compose [cite: 40]

### [OPTIONAL] SSO Integration (+10 pts)
[cite_start]If you want to earn additional points, implement SSO integration to secure access to the federation engine UI or API[cite: 42]. [cite_start]Accepted SSO methods include[cite: 43]:
* [cite_start]OAuth2 (Google, GitHub, etc.) [cite: 44]
* [cite_start]OpenID Connect [cite: 45]
* [cite_start]Keycloak integration [cite: 46]
* [cite_start]Any other SAML or OAuth federation tool (running locally) [cite: 47]

---

## 3. Technical Expectations

### Docker Compose Environment
[cite_start]You must deliver a fully functioning local environment using Docker Compose[cite: 51]:
* [cite_start]All services must start cleanly [cite: 52]
* [cite_start]Federation engine should be reachable [cite: 53]
* [cite_start]Queries must run successfully against the federated sources [cite: 54]
* [cite_start]Logs should show services running without critical errors [cite: 55]
* [cite_start]Network dependencies must be correctly configured (ports, hostnames, volumes) [cite: 56]

### SQL Federation Capabilities
[cite_start]Your implementation should demonstrate[cite: 57]:
* [cite_start]The ability to query multiple backend systems via a single SQL endpoint [cite: 59]
* [cite_start]Basic SQL operations such as[cite: 60]:
    * [cite_start]`SELECT` across one source [cite: 61]
    * [cite_start]`SELECT` joining two different sources [cite: 62]
* [cite_start]Proper connector configuration [cite: 63]
* [cite_start]Schema structure visible via catalogs [cite: 65]

### Documentation Requirements
[cite_start]You must include documentation that clearly explains[cite: 66]:
* [cite_start]**Architecture Overview:** Describe each component, explain how they interact, and reference the architecture diagram provided in the challenge[cite: 68, 69, 70, 72].
* [cite_start]**Setup Instructions:** How to clone the repository, how to install dependencies, how to run the system (e.g., `docker compose up`), and how to confirm that all services are operational[cite: 73, 74, 75, 76, 77].
* [cite_start]**[Optional] Usage Guide (+10 pts):** How to access the federation UI or CLI, and example SQL queries[cite: 78, 79, 80].
* [cite_start]**Operations:** How to add new connectors[cite: 81].
* [cite_start]**SSO Documentation (if implemented):** Configuration steps and explanation of authentication flow[cite: 82, 83, 84].

---

## 4. Deliverables

[cite_start]You must deliver the following via a **public GitHub repository**[cite: 87]:
* [cite_start][ ] A working Docker Compose environment [cite: 88]
* [cite_start][ ] All configuration files (YAML, SQL, connector configs, env files) [cite: 89]
* [cite_start][ ] Source code if applicable [cite: 90]
* [cite_start][ ] Full documentation (**README.md required**) [cite: 91]
* [cite_start][ ] [Optional] SSO implementation [cite: 92]
* [cite_start][ ] Any diagrams you create to support your explanation [cite: 93]

[cite_start]*Note: All materials should be committed cleanly and organized in a conventional project structure[cite: 94].*

---

## 5. Scoring Criteria

| Category | Points | Evaluation Details |
| :--- | :---: | :--- |
| **Execution** | **30 pts** | Completeness of implementation, correctly configured federation engine, and quality of the architecture replication. [cite_start]*(+10 extra points for Optional SSO)* [cite: 97, 98, 99, 100, 101] |
| **Run Without Errors** | **30 pts** | [cite_start]`docker compose up` should start cleanly, all services must run without critical errors, and the query engine must be usable end-to-end[cite: 102, 104, 105, 106]. |
| **Architecture** | **20 pts** | [cite_start]Clear, correct mapping to the architecture diagram provided, appropriate container networking, configuration patterns, and correct connectors/catalog setup[cite: 107, 108, 109, 110]. |
| **Documentation** | **20 pts** | Clear explanation of architecture, step-by-step setup instructions, usage examples, and troubleshooting notes. [cite_start]*(+5 extra points for Optional User Guide)*[cite: 111, 112, 114, 115, 116]. |

[cite_start]**Total Available: 100 Base Points + 15 Extra Points** [cite: 95]

---

## 6. What We Are Evaluating

[cite_start]This exercise helps assess[cite: 117]:
* [cite_start]Your ability to design and implement reliable distributed data systems [cite: 119]
* [cite_start]Your understanding of SQL federation patterns [cite: 120]
* [cite_start]Hands-on DevOps and containerization expertise [cite: 121]
* [cite_start]Documentation and communication skills [cite: 122]
* [cite_start]Your capacity to deliver production-ready components [cite: 123]
* [cite_start]How you structure complex systems in a portable environment [cite: 124]

> [cite_start]💡 **Reviewer Note:** A Senior-level candidate is expected to show strong architectural judgment, clarity of documentation, and a clean, reliable implementation[cite: 125].