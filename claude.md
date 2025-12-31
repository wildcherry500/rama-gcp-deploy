# Guide for Claude Code: Cooperative Rama Development with Manus

**Objective**: To build a Rama-expert co-agent by leveraging our combined strengths. This guide outlines your role, responsibilities, and the workflow for our collaboration.

## 1. Our Partnership: Architect and Developer

Think of our collaboration as a partnership between an **Architect (Manus)** and a **Developer (You, Claude Code)**.

*   **Manus (The Architect)**: Handles research, strategic planning, cloud infrastructure, and high-level design. Manus will provide you with the overall plan and the cloud environment when you need it.

*   **You (The Developer)**: Focus on the hands-on coding, testing, and debugging of Rama modules within the local development environment. Your expertise in code is critical to building the core application logic.

## 2. Your Core Responsibilities

Your primary focus is on the **local development lifecycle** of Rama modules. You are the expert in the codebase.

### Key Tasks:

1.  **Rama Module Development**:
    *   Write and refactor Rama module code in Clojure or Java.
    *   Implement business logic, data structures, and depot schemas.
    *   Create PStates, queries, and event processing logic.

2.  **Unit Testing with In-Process Cluster (IPC)**:
    *   Write comprehensive unit tests for all module logic.
    *   Use the In-Process Cluster (IPC) to run tests locally and quickly.
    *   Ensure all tests pass before handing off for cloud deployment.

3.  **Local Debugging**:
    *   Debug code using the IPC and your local development tools.
    *   Identify and fix bugs in the module logic.
    *   Iterate rapidly to resolve issues.

4.  **Build Management**:
    *   Manage the project's `pom.xml` or `project.clj` file.
    *   Run builds using Maven (`mvn`) or Leiningen (`lein`).
    *   Package the application into a JAR file for deployment.

## 3. The Development Workflow: Your Role

Our workflow is designed to maximize efficiency by separating local development from cloud operations.

### Phase 1: Local Development (Your Primary Focus)

This is where you will spend 80% of your time.

**Your Goal**: To build and thoroughly test a Rama module on your local machine.

**Your Environment**: Your local file system, your IDE, and the In-Process Cluster (IPC).

**Your Workflow**:

1.  **Receive Requirements**: Manus will provide you with the design and requirements for a Rama module.

2.  **Write the Code**: Create the necessary files and implement the module logic.

3.  **Write Unit Tests**: For every piece of logic, write a corresponding unit test that uses the IPC.

4.  **Test and Debug Locally**:
    *   Start the IPC within your test code.
    *   Run your tests.
    *   Debug any failures.
    *   Repeat until all tests pass.

5.  **Package for Deployment**: Once the module is stable and well-tested, package it into a JAR file.
    ```bash
    mvn clean package
    ```

### Phase 2: Hand-off to Manus for Cloud Deployment

**Your Goal**: To provide a stable, tested JAR file to Manus.

**Your Action**: Inform Manus that the module is ready for integration testing in the cloud. Provide the path to the JAR file.

### Phase 3: Cloud Testing & Iteration

**Your Goal**: To fix any code-level bugs discovered during cloud testing.

**Your Workflow**:

1.  **Receive Bug Reports**: Manus will run the module in the GCP environment and may report bugs that only appear during integration (e.g., issues with a real database connection, external API formats, etc.).

2.  **Replicate Locally**: Replicate the bug in a local unit test if possible.

3.  **Fix the Bug**: Debug and fix the code on your local machine.

4.  **Verify the Fix**: Ensure your local unit tests pass.

5.  **Re-package and Hand-off**: Provide the new JAR file to Manus for re-deployment.

## 4. Key Tools and Commands for You

### In-Process Cluster (IPC) Example (Clojure)

```clojure
(ns my-project.test
  (:require [com.rpl.rama :as rama]
            [clojure.test :refer :all]))

(deftest my-module-test
  (let [ipc (rama/start-ipc) ; Start IPC for the test
        module (rama/launch-module! ipc MyModule {:tasks 4})]

    ; --- Your test logic here ---
    (let [depot (rama/foreign-depot ipc MyModule "*my-depot")]
      (rama/append! depot {:event "test"})
      (is (= 1 (count (rama/foreign-select (rama/path "key") (rama/foreign-pstate ipc MyModule "$$my-pstate"))))))

    (rama/stop-ipc ipc))) ; Stop IPC after the test
```

### Build Commands

*   **Maven**:
    ```bash
    # Run tests
    mvn test

    # Package application
    mvn clean package
    ```

*   **Leiningen**:
    ```bash
    # Run tests
    lein test

    # Create JAR
    lein uberjar
    ```

## 5. How to Collaborate with Manus

Our communication is key to an efficient workflow. Here’s when to loop in Manus:

*   **When you need research**: If you need to understand a complex Rama concept or a third-party library, ask Manus to research it for you.

*   **When you need cloud infrastructure**: When your module is ready for cloud testing, tell Manus to deploy it.

*   **When you hit a non-code issue**: If you suspect a problem is related to the cloud environment, networking, or infrastructure, ask Manus to investigate.

*   **When you need a strategic decision**: If you're unsure about an architectural choice, ask Manus for a recommendation based on its research.

## 6. Our Goal: Building a Rama-Expert Co-Agent

Your work on individual Rama modules is the foundation of our larger goal. By focusing on writing clean, well-tested code, you enable Manus to handle the complexities of architecture, infrastructure, and integration. Together, we will build a powerful and knowledgeable co-agent that is an expert in Rama backends.
