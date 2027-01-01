/**
 * data.js — Offline University Quiz Content Store
 *
 * Structure:
 * window.QUIZ_DATA = {
 *   departments: [
 *     {
 *       id: string,
 *       name: string,
 *       description: string,
 *       icon: string, // 'code' | 'briefcase'
 *       courses: [
 *         {
 *           id: string,
 *           code: string,
 *           category: string,
 *           name: string,
 *           description: string,
 *           chapters: [
 *             {
 *               id: string,
 *               title: string,
 *               description: string,
 *               questions: {
 *                 multipleChoice: [{ id, prompt, options: [4], answerIndex, explanation }],
 *                 trueFalse:      [{ id, prompt, answer: boolean, explanation }],
 *                 matching:       [{ id, prompt, pairs: [{ left, right }], explanation }],
 *                 fillBlank:      [{ id, prompt, accepted: string[], explanation }],
 *                 shortAnswer:    [{ id, prompt, keywords: string[], modelAnswer, explanation }]
 *               }
 *             }
 *           ]
 *         }
 *       ]
 *     }
 *   ]
 * }
 */

window.QUIZ_DATA = {
  departments: [
    {
      id: "dept-cs",
      name: "Computer Science",
      description: "Algorithms, data structures, software design, and engineering practices.",
      icon: "code",
      courses: [
        {
          id: "cs-201",
          code: "CS-201",
          category: "Core Computing",
          name: "Data Structures & Algorithms",
          description: "Linear collections, trees, graphs, sorting, and asymptotic complexity.",
          chapters: [
            {
              id: "cs201-ch1",
              title: "Chapter 1: Arrays, Stacks, Queues & Complexity",
              description: "Big-O analysis, dynamic arrays, LIFO stacks, and FIFO queues.",
              questions: {
                multipleChoice: [
                  {
                    id: "cs201-c1-mc1",
                    prompt: "What is the time complexity of accessing an element by index in a contiguous array?",
                    options: ["O(1)", "O(log n)", "O(n)", "O(n log n)"],
                    answerIndex: 0,
                    explanation: "Arrays store elements in contiguous memory, so address arithmetic computes any index in constant O(1) time."
                  },
                  {
                    id: "cs201-c1-mc2",
                    prompt: "Which data structure strictly enforces Last-In, First-Out (LIFO) ordering?",
                    options: ["Queue", "Stack", "Hash Table", "Min-Heap"],
                    answerIndex: 1,
                    explanation: "A stack pushes and pops from the same top end, ensuring the most recently added item is removed first."
                  },
                  {
                    id: "cs201-c1-mc3",
                    prompt: "In a circular array queue of capacity N, which operation updates the rear index safely?",
                    options: ["(rear + 1) % N", "(rear - 1) * N", "rear / N", "rear + N"],
                    answerIndex: 0,
                    explanation: "Modulo arithmetic wraps the rear index back to 0 when it reaches the end of the underlying array."
                  },
                  {
                    id: "cs201-c1-mc4",
                    prompt: "What is the amortized time complexity of appending an element to a dynamically resizing array?",
                    options: ["O(n^2)", "O(n)", "O(1)", "O(log n)"],
                    answerIndex: 2,
                    explanation: "Doubling capacity spreads occasional O(n) copy costs over many insertions, yielding O(1) amortized time."
                  },
                  {
                    id: "cs201-c1-mc5",
                    prompt: "Which Big-O class grows slowest as input size n becomes very large?",
                    options: ["O(n)", "O(n log n)", "O(log n)", "O(2^n)"],
                    answerIndex: 2,
                    explanation: "Logarithmic growth O(log n) increases by only 1 step each time the input size doubles."
                  }
                ],
                trueFalse: [
                  {
                    id: "cs201-c1-tf1",
                    prompt: "Inserting a new element at the beginning of a fixed array of size n requires O(n) time.",
                    answer: true,
                    explanation: "All n existing elements must be shifted one position to the right to make room at index 0."
                  },
                  {
                    id: "cs201-c1-tf2",
                    prompt: "A queue removes elements from the same end where new elements are inserted.",
                    answer: false,
                    explanation: "Queues follow FIFO: items enter at the rear (enqueue) and leave from the front (dequeue)."
                  },
                  {
                    id: "cs201-c1-tf3",
                    prompt: "In Big-O notation, constant multiplicative factors like 5n are dropped to write O(n).",
                    answer: true,
                    explanation: "Asymptotic notation captures growth rate up to constant factors for sufficiently large inputs."
                  },
                  {
                    id: "cs201-c1-tf4",
                    prompt: "Stack overflow occurs when attempting to pop an element from an empty stack.",
                    answer: false,
                    explanation: "Popping from an empty stack is stack underflow; stack overflow happens when pushing onto a full stack."
                  },
                  {
                    id: "cs201-c1-tf5",
                    prompt: "Function call frames in most programming languages are managed using a call stack.",
                    answer: true,
                    explanation: "Each call pushes an activation record onto the call stack and pops it upon return."
                  }
                ],
                matching: [
                  {
                    id: "cs201-c1-mat1",
                    prompt: "Match each stack or queue operation with its standard meaning.",
                    pairs: [
                      { left: "Push", right: "Insert element onto top of stack" },
                      { left: "Pop", right: "Remove top element from stack" },
                      { left: "Enqueue", right: "Add element at rear of queue" },
                      { left: "Dequeue", right: "Remove element from front of queue" }
                    ],
                    explanation: "Push/Pop operate on the stack top; Enqueue/Dequeue operate on queue rear and front."
                  },
                  {
                    id: "cs201-c1-mat2",
                    prompt: "Match each Big-O complexity with a typical operation.",
                    pairs: [
                      { left: "O(1)", right: "Array index lookup" },
                      { left: "O(log n)", right: "Binary search in sorted array" },
                      { left: "O(n)", right: "Linear scan of unsorted list" },
                      { left: "O(n^2)", right: "Comparing all pairs in nested loops" }
                    ],
                    explanation: "Recognizing standard algorithm complexity pairings helps analyze performance quickly."
                  },
                  {
                    id: "cs201-c1-mat3",
                    prompt: "Match each linear data structure with its real-world analogy or use case.",
                    pairs: [
                      { left: "Stack", right: "Browser back-button history" },
                      { left: "Queue", right: "Printer job spooler" },
                      { left: "Deque", right: "Insert and remove at both ends" },
                      { left: "Dynamic Array", right: "Resizable list with random access" }
                    ],
                    explanation: "Each structure fits access patterns matching its insertion and removal endpoints."
                  },
                  {
                    id: "cs201-c1-mat4",
                    prompt: "Match each asymptotic bound symbol to its formal role.",
                    pairs: [
                      { left: "Big-O", right: "Asymptotic upper bound" },
                      { left: "Big-Omega", right: "Asymptotic lower bound" },
                      { left: "Big-Theta", right: "Tight asymptotic bound" },
                      { left: "Amortized", right: "Average cost per operation over sequence" }
                    ],
                    explanation: "Big-O bounds worst-case growth from above, Omega from below, and Theta tightly."
                  },
                  {
                    id: "cs201-c1-mat5",
                    prompt: "Match each linked list variant with its structural pointer layout.",
                    pairs: [
                      { left: "Singly Linked List", right: "Node points only to next node" },
                      { left: "Doubly Linked List", right: "Node stores next and previous pointers" },
                      { left: "Circular Linked List", right: "Tail links back to head" },
                      { left: "Sentinel Node", right: "Dummy boundary node simplifying edge cases" }
                    ],
                    explanation: "Extra pointers trade memory for bidirectional or wrap-around traversal."
                  }
                ],
                fillBlank: [
                  {
                    id: "cs201-c1-fb1",
                    prompt: "A queue follows the ________ scheduling principle, where the first element added is the first removed.",
                    accepted: ["FIFO", "first-in, first-out", "first in first out"],
                    explanation: "FIFO stands for First-In, First-Out."
                  },
                  {
                    id: "cs201-c1-fb2",
                    prompt: "Inspecting the top element of a stack without removing it is called ________.",
                    accepted: ["peek", "top"],
                    explanation: "The peek (or top) operation reads the top value while leaving the stack unchanged."
                  },
                  {
                    id: "cs201-c1-fb3",
                    prompt: "In a singly linked list, the final node's next pointer holds ________ (or null).",
                    accepted: ["null", "nil", "none", "nullptr"],
                    explanation: "A null reference marks the end of a linear linked list."
                  },
                  {
                    id: "cs201-c1-fb4",
                    prompt: "Binary search requires the input array to be ________ beforehand.",
                    accepted: ["sorted", "ordered"],
                    explanation: "Halving the search interval only works when elements follow a sorted order."
                  },
                  {
                    id: "cs201-c1-fb5",
                    prompt: "The worst-case time complexity of searching for a value in an unsorted singly linked list of length n is O(__).",
                    accepted: ["n"],
                    explanation: "In the worst case, every node must be visited sequentially, taking O(n) time."
                  }
                ],
                shortAnswer: [
                  {
                    id: "cs201-c1-sa1",
                    prompt: "Why does deleting a middle node from an array take O(n) time whereas deleting a known node in a doubly linked list takes O(1)?",
                    keywords: ["shift", "contiguous", "pointer", "pointers", "relocate"],
                    modelAnswer: "Arrays must shift all subsequent elements in contiguous memory, whereas a doubly linked list only updates its previous and next pointers.",
                    explanation: "Pointer rewiring avoids moving elements in memory."
                  },
                  {
                    id: "cs201-c1-sa2",
                    prompt: "Explain how a stack is used to check balanced parentheses in an expression.",
                    keywords: ["push", "pop", "opening", "closing", "match", "empty"],
                    modelAnswer: "Push each opening bracket onto the stack; on a closing bracket, pop and verify it matches; the expression is balanced if the stack ends empty.",
                    explanation: "The innermost unclosed bracket must always match the next closing bracket (LIFO)."
                  },
                  {
                    id: "cs201-c1-sa3",
                    prompt: "What does amortized O(1) insertion mean for a dynamic array?",
                    keywords: ["resize", "doubling", "average", "sequence", "cost", "copy"],
                    modelAnswer: "Although occasional capacity doubling copies take O(n) time, the average cost per insertion across a sequence of n appends remains O(1).",
                    explanation: "Geometric resizing keeps total copying work linear in n."
                  },
                  {
                    id: "cs201-c1-sa4",
                    prompt: "Contrast space complexity and time complexity in algorithm analysis.",
                    keywords: ["memory", "space", "operations", "time", "steps", "runtime"],
                    modelAnswer: "Time complexity measures how execution steps scale with input size, while space complexity measures auxiliary memory usage as input grows.",
                    explanation: "Algorithms often trade extra memory for faster runtime or vice versa."
                  },
                  {
                    id: "cs201-c1-sa5",
                    prompt: "Give one practical reason a circular buffer is preferred over a plain linear array for a fixed-size queue.",
                    keywords: ["wrap", "reuse", "shift", "shifting", "space", "o(1)"],
                    modelAnswer: "A circular buffer reuses freed front slots via wrap-around indices without shifting remaining elements on every dequeue.",
                    explanation: "Both enqueue and dequeue remain O(1) with bounded memory."
                  }
                ]
              }
            },
            {
              id: "cs201-ch2",
              title: "Chapter 2: Trees, Graphs & Sorting",
              description: "Binary search trees, BFS/DFS traversals, and O(n log n) sorting algorithms.",
              questions: {
                multipleChoice: [
                  {
                    id: "cs201-c2-mc1",
                    prompt: "Which traversal of a Binary Search Tree (BST) outputs keys in ascending sorted order?",
                    options: ["Pre-order", "In-order", "Post-order", "Level-order"],
                    answerIndex: 1,
                    explanation: "In-order visits Left subtree, then Root, then Right subtree, yielding sorted BST keys."
                  },
                  {
                    id: "cs201-c2-mc2",
                    prompt: "Which sorting algorithm guarantees O(n log n) worst-case time complexity and is stable?",
                    options: ["Quick Sort", "Merge Sort", "Selection Sort", "Bubble Sort"],
                    answerIndex: 1,
                    explanation: "Merge Sort always divides in half and merges stably in O(n log n) time."
                  },
                  {
                    id: "cs201-c2-mc3",
                    prompt: "Which data structure drives Breadth-First Search (BFS) on a graph?",
                    options: ["Stack", "Queue", "Trie", "Disjoint Set"],
                    answerIndex: 1,
                    explanation: "BFS explores vertices level by level using a FIFO queue."
                  },
                  {
                    id: "cs201-c2-mc4",
                    prompt: "In a min-heap, where is the smallest element always located?",
                    options: ["At the root", "At the rightmost leaf", "At the middle index", "At any leaf"],
                    answerIndex: 0,
                    explanation: "The min-heap property requires every parent to be <= its children, placing the minimum at index 0."
                  },
                  {
                    id: "cs201-c2-mc5",
                    prompt: "What is the maximum number of edges in a simple undirected graph with V vertices?",
                    options: ["V", "V - 1", "V(V - 1) / 2", "2^V"],
                    answerIndex: 2,
                    explanation: "Every pair of distinct vertices can share at most one edge, giving C(V, 2) = V(V - 1) / 2."
                  }
                ],
                trueFalse: [
                  {
                    id: "cs201-c2-tf1",
                    prompt: "Depth-First Search (DFS) can be implemented naturally with recursion or an explicit stack.",
                    answer: true,
                    explanation: "Recursion uses the system call stack, which behaves identically to an explicit stack."
                  },
                  {
                    id: "cs201-c2-tf2",
                    prompt: "Quick Sort has an average time complexity of O(n log n) and a worst-case complexity of O(n log n).",
                    answer: false,
                    explanation: "Quick Sort's worst-case complexity is O(n^2) when pivot choices repeatedly create unbalanced partitions."
                  },
                  {
                    id: "cs201-c2-tf3",
                    prompt: "Every connected undirected graph with V vertices and V - 1 edges is a tree.",
                    answer: true,
                    explanation: "A connected graph with V - 1 edges cannot contain any cycle, satisfying the definition of a tree."
                  },
                  {
                    id: "cs201-c2-tf4",
                    prompt: "Dijkstra's shortest path algorithm works correctly even when edges have negative weights.",
                    answer: false,
                    explanation: "Dijkstra assumes greedy settled distances never decrease; negative edges require Bellman-Ford."
                  },
                  {
                    id: "cs201-c2-tf5",
                    prompt: "An adjacency list uses O(V + E) space, making it efficient for sparse graphs.",
                    answer: true,
                    explanation: "Unlike an O(V^2) matrix, an adjacency list stores only existing edges."
                  }
                ],
                matching: [
                  {
                    id: "cs201-c2-mat1",
                    prompt: "Match each tree traversal with its visitation order.",
                    pairs: [
                      { left: "Pre-order", right: "Root -> Left -> Right" },
                      { left: "In-order", right: "Left -> Root -> Right" },
                      { left: "Post-order", right: "Left -> Right -> Root" },
                      { left: "Level-order", right: "Depth by depth using queue" }
                    ],
                    explanation: "The prefix (Pre/In/Post) indicates when the root node is visited relative to children."
                  },
                  {
                    id: "cs201-c2-mat2",
                    prompt: "Match each graph algorithm with its primary purpose.",
                    pairs: [
                      { left: "BFS", right: "Shortest path in unweighted graph" },
                      { left: "Dijkstra", right: "Shortest path with non-negative weights" },
                      { left: "Kruskal", right: "Minimum spanning tree via sorted edges" },
                      { left: "Topological Sort", right: "Linear ordering of a DAG" }
                    ],
                    explanation: "Different graph problems pair with traversal, greedy MST, or DAG ordering strategies."
                  },
                  {
                    id: "cs201-c2-mat3",
                    prompt: "Match each sorting algorithm with a defining property.",
                    pairs: [
                      { left: "Merge Sort", right: "Stable O(n log n) with O(n) extra space" },
                      { left: "Insertion Sort", right: "Fast O(n) on nearly sorted inputs" },
                      { left: "Heap Sort", right: "In-place O(n log n) worst case" },
                      { left: "Counting Sort", right: "Non-comparison linear time on small integers" }
                    ],
                    explanation: "Sorting choices balance stability, auxiliary memory, and input distribution."
                  },
                  {
                    id: "cs201-c2-mat4",
                    prompt: "Match each tree concept to its definition.",
                    pairs: [
                      { left: "Leaf Node", right: "Node with zero children" },
                      { left: "Height", right: "Longest path from root to leaf" },
                      { left: "Balanced BST", right: "Keeps height O(log n)" },
                      { left: "Root", right: "Topmost node with no parent" }
                    ],
                    explanation: "Height bounds directly control search and insertion time in binary search trees."
                  },
                  {
                    id: "cs201-c2-mat5",
                    prompt: "Match each graph representation to its trade-off.",
                    pairs: [
                      { left: "Adjacency Matrix", right: "O(1) edge lookup, O(V^2) space" },
                      { left: "Adjacency List", right: "O(V + E) space, fast neighbor iteration" },
                      { left: "Edge List", right: "Simple list of (u, v, w) tuples" },
                      { left: "Union-Find", right: "Tracks connected components efficiently" }
                    ],
                    explanation: "Dense graphs favor matrices while sparse graphs favor adjacency lists."
                  }
                ],
                fillBlank: [
                  {
                    id: "cs201-c2-fb1",
                    prompt: "A directed graph containing no cycles is called a ________ (use the common 3-letter acronym).",
                    accepted: ["DAG", "directed acyclic graph"],
                    explanation: "DAG stands for Directed Acyclic Graph."
                  },
                  {
                    id: "cs201-c2-fb2",
                    prompt: "The worst-case search complexity of an unbalanced Binary Search Tree with n nodes is O(__).",
                    accepted: ["n"],
                    explanation: "Inserting sorted keys creates a skewed chain of height n."
                  },
                  {
                    id: "cs201-c2-fb3",
                    prompt: "A sorting algorithm that preserves the relative order of equal keys is called ________.",
                    accepted: ["stable"],
                    explanation: "Stability keeps equal-key elements in their original input order."
                  },
                  {
                    id: "cs201-c2-fb4",
                    prompt: "In Kruskal's algorithm, the ________ data structure detects whether adding an edge creates a cycle.",
                    accepted: ["union-find", "disjoint set", "disjoint-set"],
                    explanation: "Disjoint Set (Union-Find) merges components and checks connectivity in nearly O(1) amortized time."
                  },
                  {
                    id: "cs201-c2-fb5",
                    prompt: "Building a binary heap from an unsorted array of n items takes O(__) time.",
                    accepted: ["n"],
                    explanation: "Bottom-up heapify runs in linear O(n) time."
                  }
                ],
                shortAnswer: [
                  {
                    id: "cs201-c2-sa1",
                    prompt: "Why does BFS find the shortest path in an unweighted graph while DFS does not?",
                    keywords: ["level", "distance", "queue", "layer", "first", "edges"],
                    modelAnswer: "BFS explores vertices in non-decreasing order of edge distance from the source (layer by layer), so the first visit to any vertex uses the fewest edges.",
                    explanation: "DFS plunges down one branch before exploring closer neighbors."
                  },
                  {
                    id: "cs201-c2-sa2",
                    prompt: "What problem do self-balancing trees like AVL or Red-Black trees solve?",
                    keywords: ["height", "log", "skewed", "unbalanced", "worst", "balance"],
                    modelAnswer: "They maintain O(log n) tree height via rotations so search, insert, and delete never degrade to O(n) on skewed inputs.",
                    explanation: "Rotations rebalance subtrees after updates."
                  },
                  {
                    id: "cs201-c2-sa3",
                    prompt: "When would you choose an adjacency list over an adjacency matrix?",
                    keywords: ["sparse", "edges", "memory", "space", "neighbors"],
                    modelAnswer: "For sparse graphs with far fewer than V^2 edges, an adjacency list saves memory (O(V + E)) and iterates neighbors faster.",
                    explanation: "Most real-world networks (roads, web links, dependencies) are sparse."
                  },
                  {
                    id: "cs201-c2-sa4",
                    prompt: "Explain what a Minimum Spanning Tree (MST) of a weighted connected graph is.",
                    keywords: ["connects", "vertices", "minimum", "weight", "cycle", "acyclic"],
                    modelAnswer: "An MST is an acyclic subset of edges connecting all vertices with the smallest possible total edge weight.",
                    explanation: "An MST always has exactly V - 1 edges."
                  },
                  {
                    id: "cs201-c2-sa5",
                    prompt: "Briefly explain how Merge Sort applies divide-and-conquer.",
                    keywords: ["split", "divide", "half", "recursively", "merge", "sorted"],
                    modelAnswer: "Merge Sort splits the array into two halves, sorts each half recursively, and merges the two sorted halves in linear time.",
                    explanation: "Log(n) split levels each do O(n) merge work."
                  }
                ]
              }
            }
          ]
        },
        {
          id: "cs-301",
          code: "CS-301",
          category: "Systems & Design",
          name: "Software Engineering",
          description: "SDLC models, requirements engineering, design patterns, and QA testing.",
          chapters: [
            {
              id: "cs301-ch1",
              title: "Chapter 1: SDLC & Requirements Engineering",
              description: "Waterfall, Agile Scrum, SRS documents, and architectural modularity.",
              questions: {
                multipleChoice: [
                  {
                    id: "cs301-c1-mc1",
                    prompt: "Which SDLC model pairs each development phase directly with a corresponding testing level?",
                    options: ["Waterfall Model", "V-Model", "Big Bang Model", "Code-and-Fix"],
                    answerIndex: 1,
                    explanation: "The V-Model maps requirements, architecture, and module design directly to acceptance, system, and unit tests."
                  },
                  {
                    id: "cs301-c1-mc2",
                    prompt: "In Scrum, who prioritizes the Product Backlog based on stakeholder value?",
                    options: ["Scrum Master", "Product Owner", "QA Tester", "Database Admin"],
                    answerIndex: 1,
                    explanation: "The Product Owner owns and orders the Product Backlog to maximize product value."
                  },
                  {
                    id: "cs301-c1-mc3",
                    prompt: "Which requirement describes system response time, availability, or security?",
                    options: ["Functional requirement", "Non-functional requirement", "User story card", "Syntax rule"],
                    answerIndex: 1,
                    explanation: "Non-functional requirements specify quality attributes and constraints such as latency and uptime."
                  },
                  {
                    id: "cs301-c1-mc4",
                    prompt: "High cohesion paired with low coupling is desirable because it makes modules:",
                    options: ["Harder to test", "Easier to maintain and reuse", "Tightly dependent on globals", "Slower to compile"],
                    answerIndex: 1,
                    explanation: "Focused responsibilities (high cohesion) and minimal interdependencies (low coupling) simplify change."
                  },
                  {
                    id: "cs301-c1-mc5",
                    prompt: "Which diagram captures interactions between external actors and system use cases?",
                    options: ["Use Case Diagram", "Memory Map", "Gantt Chart", "Truth Table"],
                    answerIndex: 0,
                    explanation: "UML Use Case diagrams show actors and the functional goals they accomplish with the system."
                  }
                ],
                trueFalse: [
                  {
                    id: "cs301-c1-tf1",
                    prompt: "In Agile Scrum, external stakeholders may freely add extra scope mid-sprint without team agreement.",
                    answer: false,
                    explanation: "Sprint scope is protected during a sprint so the team can reliably deliver the Sprint Goal."
                  },
                  {
                    id: "cs301-c1-tf2",
                    prompt: "A Software Requirements Specification (SRS) should describe WHAT the system does rather than dictating low-level code syntax.",
                    answer: true,
                    explanation: "Requirements define observable behavior and constraints before implementation decisions."
                  },
                  {
                    id: "cs301-c1-tf3",
                    prompt: "The Waterfall model works best when requirements are volatile and expected to change weekly.",
                    answer: false,
                    explanation: "Iterative or Agile models handle changing requirements far better than sequential Waterfall."
                  },
                  {
                    id: "cs301-c1-tf4",
                    prompt: "A requirements traceability matrix links each requirement to its design elements and test cases.",
                    answer: true,
                    explanation: "Traceability ensures every requirement is implemented and verified."
                  },
                  {
                    id: "cs301-c1-tf5",
                    prompt: "Technical debt refers to extra future rework caused by choosing a quick shortcut over a clean design.",
                    answer: true,
                    explanation: "Accumulated shortcuts slow down future changes until refactored."
                  }
                ],
                matching: [
                  {
                    id: "cs301-c1-mat1",
                    prompt: "Match each Scrum role or artifact with its responsibility.",
                    pairs: [
                      { left: "Product Owner", right: "Prioritizes Product Backlog" },
                      { left: "Scrum Master", right: "Removes impediments and coaches team" },
                      { left: "Sprint Backlog", right: "Selected work items for current sprint" },
                      { left: "Retrospective", right: "Inspects process and plans improvements" }
                    ],
                    explanation: "Scrum separates product value ownership, process facilitation, and technical delivery."
                  },
                  {
                    id: "cs301-c1-mat2",
                    prompt: "Match each SOLID principle letter to its core idea.",
                    pairs: [
                      { left: "Single Responsibility", right: "One reason to change per class" },
                      { left: "Open/Closed", right: "Open for extension, closed for modification" },
                      { left: "Liskov Substitution", right: "Subtypes usable anywhere base type is expected" },
                      { left: "Dependency Inversion", right: "Depend on abstractions, not concretions" }
                    ],
                    explanation: "SOLID principles guide maintainable object-oriented architecture."
                  },
                  {
                    id: "cs301-c1-mat3",
                    prompt: "Match each feasibility dimension with what it evaluates.",
                    pairs: [
                      { left: "Technical Feasibility", right: "Available tools, skills, and architecture" },
                      { left: "Economic Feasibility", right: "Cost-benefit and ROI analysis" },
                      { left: "Schedule Feasibility", right: "Ability to meet target deadlines" },
                      { left: "Operational Feasibility", right: "User adoption and workflow fit" }
                    ],
                    explanation: "Feasibility studies verify viability across technical, financial, schedule, and operational axes."
                  },
                  {
                    id: "cs301-c1-mat4",
                    prompt: "Match each SDLC process model to its key trait.",
                    pairs: [
                      { left: "Waterfall", right: "Sequential phases with gated sign-off" },
                      { left: "Spiral", right: "Risk-driven iterative cycles" },
                      { left: "Agile", right: "Short timeboxed increments and feedback" },
                      { left: "Prototyping", right: "Early mockups to clarify requirements" }
                    ],
                    explanation: "Choosing a lifecycle model depends on risk, requirement clarity, and delivery cadence."
                  },
                  {
                    id: "cs301-c1-mat5",
                    prompt: "Match each requirement type with an example.",
                    pairs: [
                      { left: "Functional", right: "Student submits quiz and views score" },
                      { left: "Performance", right: "Quiz loads in under 300 ms" },
                      { left: "Reliability", right: "Attempt saves safely if power drops" },
                      { left: "Usability", right: "Clear labels and accessible contrast" }
                    ],
                    explanation: "Functional requirements describe features; non-functional requirements describe quality metrics."
                  }
                ],
                fillBlank: [
                  {
                    id: "cs301-c1-fb1",
                    prompt: "The formal document specifying functional and non-functional requirements is abbreviated as ________.",
                    accepted: ["SRS", "software requirements specification"],
                    explanation: "SRS stands for Software Requirements Specification."
                  },
                  {
                    id: "cs301-c1-fb2",
                    prompt: "Hiding internal object state behind a public interface is called ________.",
                    accepted: ["encapsulation", "data encapsulation"],
                    explanation: "Encapsulation reduces coupling by protecting internal implementation details."
                  },
                  {
                    id: "cs301-c1-fb3",
                    prompt: "In Agile Scrum, a timeboxed development iteration (typically 1–4 weeks) is called a ________.",
                    accepted: ["sprint"],
                    explanation: "A Sprint produces a potentially shippable increment."
                  },
                  {
                    id: "cs301-c1-fb4",
                    prompt: "The degree to which elements inside a single module belong together is called ________.",
                    accepted: ["cohesion"],
                    explanation: "High cohesion keeps each module focused on one clear responsibility."
                  },
                  {
                    id: "cs301-c1-fb5",
                    prompt: "Improving internal code structure without changing external behavior is known as ________.",
                    accepted: ["refactoring", "code refactoring"],
                    explanation: "Refactoring cleans design and reduces technical debt while preserving functionality."
                  }
                ],
                shortAnswer: [
                  {
                    id: "cs301-c1-sa1",
                    prompt: "Why do software engineers aim for low coupling and high cohesion?",
                    keywords: ["maintain", "change", "independent", "reuse", "understand", "test"],
                    modelAnswer: "High cohesion keeps modules focused and understandable, while low coupling minimizes ripple effects when one module changes or is tested.",
                    explanation: "Modular boundaries lower maintenance cost and bug propagation."
                  },
                  {
                    id: "cs301-c1-sa2",
                    prompt: "What is the main advantage of iterative Agile delivery over a single long Waterfall release?",
                    keywords: ["feedback", "early", "change", "risk", "incremental", "adapt"],
                    modelAnswer: "Frequent working increments gather early user feedback, adapt to changing needs, and surface integration risks early.",
                    explanation: "Short feedback loops prevent building the wrong product."
                  },
                  {
                    id: "cs301-c1-sa3",
                    prompt: "Distinguish between a functional requirement and a non-functional requirement.",
                    keywords: ["feature", "behavior", "quality", "performance", "constraint", "how"],
                    modelAnswer: "A functional requirement defines what behavior or feature the system provides, whereas a non-functional requirement specifies quality constraints like speed, security, or availability.",
                    explanation: "Both must be verifiable during testing."
                  },
                  {
                    id: "cs301-c1-sa4",
                    prompt: "Why is requirements validation performed before full implementation begins?",
                    keywords: ["cost", "defect", "rework", "stakeholder", "expectation", "expensive"],
                    modelAnswer: "Catching misunderstandings early avoids expensive rework during coding or after deployment.",
                    explanation: "Fixing a requirements defect in production costs far more than fixing it in review."
                  },
                  {
                    id: "cs301-c1-sa5",
                    prompt: "What is the purpose of a Sprint Retrospective?",
                    keywords: ["improve", "process", "team", "reflect", "action", "better"],
                    modelAnswer: "The team reflects on how the sprint went and identifies concrete process improvements for the next sprint.",
                    explanation: "Retrospectives drive continuous team improvement."
                  }
                ]
              }
            },
            {
              id: "cs301-ch2",
              title: "Chapter 2: Software Testing & Quality Assurance",
              description: "Verification vs validation, black/white-box testing, and regression.",
              questions: {
                multipleChoice: [
                  {
                    id: "cs301-c2-mc1",
                    prompt: "Which testing technique derives test cases solely from external specifications without reading source code?",
                    options: ["White-box testing", "Black-box testing", "Branch coverage", "Mutation testing"],
                    answerIndex: 1,
                    explanation: "Black-box testing treats the component as opaque and tests inputs vs expected outputs."
                  },
                  {
                    id: "cs301-c2-mc2",
                    prompt: "Which test level verifies the interaction between two or more integrated modules?",
                    options: ["Unit testing", "Integration testing", "Smoke testing", "Mutation testing"],
                    answerIndex: 1,
                    explanation: "Integration testing checks interfaces and data flow across combined modules."
                  },
                  {
                    id: "cs301-c2-mc3",
                    prompt: "Boundary Value Analysis focuses test cases on:",
                    options: ["Random text strings", "Edge values just below, at, and above limits", "Only valid middle values", "Code comments"],
                    answerIndex: 1,
                    explanation: "Off-by-one bugs cluster around range boundaries, making edge values high-yield test cases."
                  },
                  {
                    id: "cs301-c2-mc4",
                    prompt: "In the testing pyramid, which layer should contain the largest number of fast automated tests?",
                    options: ["Manual UI tests", "End-to-End tests", "Unit tests", "Beta tests"],
                    answerIndex: 2,
                    explanation: "Unit tests run in milliseconds and isolate bugs quickly, forming the wide base of the pyramid."
                  },
                  {
                    id: "cs301-c2-mc5",
                    prompt: "Static analysis tools inspect software:",
                    options: ["Without executing the program", "Only during production traffic", "Only on mobile GPUs", "By deleting tests"],
                    answerIndex: 0,
                    explanation: "Linters and type checkers detect defects by parsing source code without running it."
                  }
                ],
                trueFalse: [
                  {
                    id: "cs301-c2-tf1",
                    prompt: "100% statement coverage guarantees that a program is completely bug-free.",
                    answer: false,
                    explanation: "Statement coverage can miss untested branches, boundary inputs, and missing requirements."
                  },
                  {
                    id: "cs301-c2-tf2",
                    prompt: "Regression testing re-runs existing tests after changes to ensure previously working features still pass.",
                    answer: true,
                    explanation: "Automated regression suites catch unintended side effects quickly."
                  },
                  {
                    id: "cs301-c2-tf3",
                    prompt: "A mock or stub replaces a slow external dependency so unit tests remain fast and deterministic.",
                    answer: true,
                    explanation: "Test doubles isolate the unit under test from databases or network services."
                  },
                  {
                    id: "cs301-c2-tf4",
                    prompt: "Acceptance testing is usually performed only on private helper functions.",
                    answer: false,
                    explanation: "Acceptance testing validates end-to-end user requirements against business criteria."
                  },
                  {
                    id: "cs301-c2-tf5",
                    prompt: "Exhaustive testing of every possible input combination is usually infeasible for non-trivial programs.",
                    answer: true,
                    explanation: "Input spaces explode combinatorially, so equivalence partitioning and boundary testing are used."
                  }
                ],
                matching: [
                  {
                    id: "cs301-c2-mat1",
                    prompt: "Match each test level with its primary scope.",
                    pairs: [
                      { left: "Unit Test", right: "Single function or class in isolation" },
                      { left: "Integration Test", right: "Interaction between collaborating modules" },
                      { left: "System Test", right: "Complete integrated application" },
                      { left: "Acceptance Test", right: "Readiness against user requirements" }
                    ],
                    explanation: "Test levels progress from fine-grained code units to full stakeholder validation."
                  },
                  {
                    id: "cs301-c2-mat2",
                    prompt: "Match each testing concept with its description.",
                    pairs: [
                      { left: "Verification", right: "Building the product right (meets specs)" },
                      { left: "Validation", right: "Building the right product (meets user needs)" },
                      { left: "Regression", right: "Re-testing after edits to catch breakage" },
                      { left: "Code Coverage", right: "Metric of lines or branches executed" }
                    ],
                    explanation: "Verification checks conformance to specs while validation checks real user fit."
                  },
                  {
                    id: "cs301-c2-mat3",
                    prompt: "Match each test design technique with how it chooses inputs.",
                    pairs: [
                      { left: "Equivalence Partitioning", right: "Groups inputs that behave similarly" },
                      { left: "Boundary Value Analysis", right: "Tests min, max, and adjacent values" },
                      { left: "Branch Testing", right: "Exercises true and false paths" },
                      { left: "Smoke Testing", right: "Quick sanity check of core startup" }
                    ],
                    explanation: "Systematic test design maximizes defect detection with fewer redundant cases."
                  },
                  {
                    id: "cs301-c2-mat4",
                    prompt: "Match each test double with its behavior.",
                    pairs: [
                      { left: "Stub", right: "Returns canned answers to calls" },
                      { left: "Mock", right: "Verifies expected interactions/calls" },
                      { left: "Fake", right: "Working lightweight in-memory implementation" },
                      { left: "Spy", right: "Records calls made to real or wrapped object" }
                    ],
                    explanation: "Test doubles enable fast, offline, deterministic testing."
                  },
                  {
                    id: "cs301-c2-mat5",
                    prompt: "Match each defect-related term with its definition.",
                    pairs: [
                      { left: "Error", right: "Human mistake made while coding" },
                      { left: "Fault (Bug)", right: "Flaw inside source code" },
                      { left: "Failure", right: "Incorrect observable behavior at runtime" },
                      { left: "Root Cause", right: "Underlying reason defect occurred" }
                    ],
                    explanation: "An error creates a fault in code, which may manifest as a runtime failure."
                  }
                ],
                fillBlank: [
                  {
                    id: "cs301-c2-fb1",
                    prompt: "Testing internal paths, branches, and conditions using source code knowledge is called ________ testing.",
                    accepted: ["white-box", "white box", "glass-box", "structural"],
                    explanation: "White-box testing inspects internal control flow."
                  },
                  {
                    id: "cs301-c2-fb2",
                    prompt: "The practice of writing a failing automated test before implementing the production code is called ________.",
                    accepted: ["TDD", "test-driven development", "test driven development"],
                    explanation: "TDD follows Red -> Green -> Refactor cycles."
                  },
                  {
                    id: "cs301-c2-fb3",
                    prompt: "Re-running tests after a bug fix to ensure nothing else broke is called ________ testing.",
                    accepted: ["regression", "regression testing"],
                    explanation: "Regression tests guard existing functionality."
                  },
                  {
                    id: "cs301-c2-fb4",
                    prompt: "A lightweight in-memory database used in unit tests instead of production SQLite is a test ________.",
                    accepted: ["fake"],
                    explanation: "A fake provides a working simplified implementation for testing."
                  },
                  {
                    id: "cs301-c2-fb5",
                    prompt: "Dividing an input range into valid and invalid groups that behave identically is called equivalence ________.",
                    accepted: ["partitioning", "classes"],
                    explanation: "Equivalence partitioning avoids redundant test cases inside the same class."
                  }
                ],
                shortAnswer: [
                  {
                    id: "cs301-c2-sa1",
                    prompt: "Explain the difference between software verification and software validation.",
                    keywords: ["right", "spec", "specifications", "user", "needs", "building"],
                    modelAnswer: "Verification asks 'Are we building the product right?' (against specs), while validation asks 'Are we building the right product?' (meeting user needs).",
                    explanation: "Both reviews and execution tests contribute to V&V."
                  },
                  {
                    id: "cs301-c2-sa2",
                    prompt: "Why does the testing pyramid recommend more unit tests than end-to-end UI tests?",
                    keywords: ["fast", "faster", "cheap", "flaky", "isolate", "feedback"],
                    modelAnswer: "Unit tests are much faster, less flaky, cheaper to maintain, and pinpoint exact failing functions immediately.",
                    explanation: "End-to-end tests remain valuable in smaller numbers for critical user journeys."
                  },
                  {
                    id: "cs301-c2-sa3",
                    prompt: "Why is 100% statement coverage insufficient to guarantee correctness?",
                    keywords: ["branch", "edge", "missing", "logic", "path", "condition"],
                    modelAnswer: "Statement coverage can execute every line once while still missing false branches, edge inputs, or omitted requirements.",
                    explanation: "Branch and boundary testing provide stronger coverage."
                  },
                  {
                    id: "cs301-c2-sa4",
                    prompt: "How does Boundary Value Analysis catch common programming bugs?",
                    keywords: ["edge", "limit", "off-by-one", "min", "max", "boundary"],
                    modelAnswer: "Developers frequently miswrite < vs <= at range boundaries, so testing values right at and adjacent to limits catches off-by-one errors.",
                    explanation: "Boundary tests complement equivalence partitioning."
                  },
                  {
                    id: "cs301-c2-sa5",
                    prompt: "What is the role of Continuous Integration (CI) in software quality?",
                    keywords: ["automate", "build", "test", "merge", "early", "catch"],
                    modelAnswer: "CI automatically builds and runs tests on every code change so integration bugs are caught before merging.",
                    explanation: "Automated checks keep the main branch releasable."
                  }
                ]
              }
            }
          ]
        }
      ]
    },
    {
      id: "dept-bus",
      name: "Business",
      description: "Management strategy, leadership, financial reporting, and cost accounting.",
      icon: "briefcase",
      courses: [
        {
          id: "bus-201",
          code: "BUS-201",
          category: "Management",
          name: "Principles of Management",
          description: "Planning, organizing, leading, controlling, and strategic operations.",
          chapters: [
            {
              id: "bus201-ch1",
              title: "Chapter 1: Management Functions & Strategy",
              description: "POLC framework, SWOT analysis, and competitive advantage.",
              questions: {
                multipleChoice: [
                  {
                    id: "bus201-c1-mc1",
                    prompt: "Which four functions form the classic management framework?",
                    options: [
                      "Planning, Organizing, Leading, Controlling",
                      "Coding, Testing, Deploying, Billing",
                      "Hiring, Firing, Auditing, Investing",
                      "Selling, Advertising, Shipping, Returning"
                    ],
                    answerIndex: 0,
                    explanation: "The POLC framework summarizes core managerial responsibilities: Planning, Organizing, Leading, and Controlling."
                  },
                  {
                    id: "bus201-c1-mc2",
                    prompt: "In a SWOT analysis, which two factors represent internal organizational characteristics?",
                    options: [
                      "Opportunities and Threats",
                      "Strengths and Weaknesses",
                      "Strengths and Opportunities",
                      "Weaknesses and Threats"
                    ],
                    answerIndex: 1,
                    explanation: "Strengths and Weaknesses are internal to the organization; Opportunities and Threats are external."
                  },
                  {
                    id: "bus201-c1-mc3",
                    prompt: "Setting measurable goals and deciding the actions needed to achieve them belongs to:",
                    options: ["Controlling", "Planning", "Staffing", "Auditing"],
                    answerIndex: 1,
                    explanation: "Planning defines objectives and maps out strategies and resources to reach them."
                  },
                  {
                    id: "bus201-c1-mc4",
                    prompt: "Comparing actual performance against planned targets and correcting deviations is:",
                    options: ["Controlling", "Brainstorming", "Forecasting", "Delegating"],
                    answerIndex: 0,
                    explanation: "The controlling function monitors metrics and triggers corrective action when results diverge."
                  },
                  {
                    id: "bus201-c1-mc5",
                    prompt: "Which managerial level focuses primarily on long-term corporate strategy and mission?",
                    options: ["First-line supervisors", "Top-level executives", "Interns", "Shift clerks"],
                    answerIndex: 1,
                    explanation: "Top management sets organization-wide vision, strategy, and multi-year direction."
                  }
                ],
                trueFalse: [
                  {
                    id: "bus201-c1-tf1",
                    prompt: "Efficiency means doing things right (minimizing wasted resources), while effectiveness means doing the right things (achieving goals).",
                    answer: true,
                    explanation: "Managers balance resource efficiency with goal effectiveness."
                  },
                  {
                    id: "bus201-c1-tf2",
                    prompt: "In SWOT analysis, rising competitor prices and market growth are classified as internal Weaknesses.",
                    answer: false,
                    explanation: "External market trends and competitors belong to Opportunities and Threats."
                  },
                  {
                    id: "bus201-c1-tf3",
                    prompt: "Delegation transfers task authority while the manager retains ultimate accountability.",
                    answer: true,
                    explanation: "Managers empower subordinates with authority but remain accountable for overall outcomes."
                  },
                  {
                    id: "bus201-c1-tf4",
                    prompt: "SMART goals should be vague so employees can interpret them differently.",
                    answer: false,
                    explanation: "SMART stands for Specific, Measurable, Achievable, Relevant, and Time-bound."
                  },
                  {
                    id: "bus201-c1-tf5",
                    prompt: "A mission statement explains why an organization exists and whom it serves.",
                    answer: true,
                    explanation: "Mission defines current purpose, whereas vision paints the desired future state."
                  }
                ],
                matching: [
                  {
                    id: "bus201-c1-mat1",
                    prompt: "Match each management function with its core activity.",
                    pairs: [
                      { left: "Planning", right: "Define goals and strategies" },
                      { left: "Organizing", right: "Assign tasks and structure teams" },
                      { left: "Leading", right: "Motivate and guide people" },
                      { left: "Controlling", right: "Monitor KPIs and correct course" }
                    ],
                    explanation: "Each POLC function supports coordinated execution."
                  },
                  {
                    id: "bus201-c1-mat2",
                    prompt: "Match each SWOT component with an example.",
                    pairs: [
                      { left: "Strength", right: "Strong engineering brand reputation" },
                      { left: "Weakness", right: "Outdated internal IT systems" },
                      { left: "Opportunity", right: "Growing demand in new region" },
                      { left: "Threat", right: "New low-cost competitor entering" }
                    ],
                    explanation: "SWOT separates internal capabilities from external market forces."
                  },
                  {
                    id: "bus201-c1-mat3",
                    prompt: "Match each Mintzberg managerial skill category to its focus.",
                    pairs: [
                      { left: "Technical Skills", right: "Job-specific domain expertise" },
                      { left: "Human Skills", right: "Communication and teamwork" },
                      { left: "Conceptual Skills", right: "Big-picture strategic thinking" },
                      { left: "Decision Skills", right: "Evaluating trade-offs under uncertainty" }
                    ],
                    explanation: "Conceptual skills grow in importance at senior levels; technical skills dominate first-line roles."
                  },
                  {
                    id: "bus201-c1-mat4",
                    prompt: "Match each Porter competitive strategy to its approach.",
                    pairs: [
                      { left: "Cost Leadership", right: "Lowest operational cost in industry" },
                      { left: "Differentiation", right: "Unique value customers pay more for" },
                      { left: "Focus Strategy", right: "Serving a specialized niche segment" },
                      { left: "Benchmarking", right: "Comparing processes against top peers" }
                    ],
                    explanation: "Firms gain advantage by leading on cost, differentiation, or niche focus."
                  },
                  {
                    id: "bus201-c1-mat5",
                    prompt: "Match each planning horizon to its typical timeframe.",
                    pairs: [
                      { left: "Strategic Plan", right: "3–5+ years company-wide direction" },
                      { left: "Tactical Plan", right: "1–2 years departmental execution" },
                      { left: "Operational Plan", right: "Weekly or monthly routine schedules" },
                      { left: "Contingency Plan", right: "Backup response for disruptions" }
                    ],
                    explanation: "Plans cascade from long-term strategy down to daily operations."
                  }
                ],
                fillBlank: [
                  {
                    id: "bus201-c1-fb1",
                    prompt: "In the SMART goal acronym, the 'M' stands for ________.",
                    accepted: ["measurable"],
                    explanation: "Measurable goals define concrete metrics to track progress."
                  },
                  {
                    id: "bus201-c1-fb2",
                    prompt: "The number of subordinates reporting directly to a single manager is called the ________ of control.",
                    accepted: ["span"],
                    explanation: "Span of control shapes organizational hierarchy width."
                  },
                  {
                    id: "bus201-c1-fb3",
                    prompt: "In SWOT analysis, external favorable trends are called ________.",
                    accepted: ["opportunities"],
                    explanation: "Opportunities are external conditions a firm can leverage."
                  },
                  {
                    id: "bus201-c1-fb4",
                    prompt: "A clear visual metric used to track progress toward strategic objectives is abbreviated as ________.",
                    accepted: ["KPI", "key performance indicator"],
                    explanation: "KPIs quantify how effectively objectives are being met."
                  },
                  {
                    id: "bus201-c1-fb5",
                    prompt: "Achieving organizational goals with minimal wasted time or money combines effectiveness and ________.",
                    accepted: ["efficiency"],
                    explanation: "Efficiency measures input-to-output resource optimization."
                  }
                ],
                shortAnswer: [
                  {
                    id: "bus201-c1-sa1",
                    prompt: "Contrast effectiveness and efficiency in management.",
                    keywords: ["goals", "right", "resources", "waste", "output", "minimize"],
                    modelAnswer: "Effectiveness means achieving the right organizational goals, whereas efficiency means accomplishing them with minimal wasted resources.",
                    explanation: "A firm should be both effective (right target) and efficient (low waste)."
                  },
                  {
                    id: "bus201-c1-sa2",
                    prompt: "Why do organizations conduct a SWOT analysis before setting strategy?",
                    keywords: ["internal", "external", "strengths", "weaknesses", "opportunities", "threats"],
                    modelAnswer: "SWOT aligns internal strengths and weaknesses with external opportunities and threats so leaders choose realistic, competitive strategies.",
                    explanation: "It links self-assessment with environmental scanning."
                  },
                  {
                    id: "bus201-c1-sa3",
                    prompt: "Explain why conceptual skills become more critical as a manager is promoted.",
                    keywords: ["big picture", "strategy", "complex", "organization", "long-term", "departments"],
                    modelAnswer: "Senior leaders coordinate multiple departments and long-term strategy, requiring big-picture systems thinking rather than only hands-on technical tasks.",
                    explanation: "Technical skills remain helpful, but holistic judgment dominates executive roles."
                  },
                  {
                    id: "bus201-c1-sa4",
                    prompt: "What happens if planning occurs without the controlling function?",
                    keywords: ["track", "measure", "deviation", "correct", "feedback", "goals"],
                    modelAnswer: "Without controlling, managers cannot detect deviations from targets or make timely corrections to stay on track.",
                    explanation: "Planning and controlling form a closed feedback loop."
                  },
                  {
                    id: "bus201-c1-sa5",
                    prompt: "Give one benefit of clear delegation in a growing team.",
                    keywords: ["empower", "develop", "workload", "focus", "skills", "faster"],
                    modelAnswer: "Delegation frees managers for higher-priority strategy while developing employees' skills and speeding up execution.",
                    explanation: "Effective delegation builds organizational capacity."
                  }
                ]
              }
            },
            {
              id: "bus201-ch2",
              title: "Chapter 2: Operations & Organizational Behavior",
              description: "Lean operations, motivation theories, and team leadership.",
              questions: {
                multipleChoice: [
                  {
                    id: "bus201-c2-mc1",
                    prompt: "Which operations approach minimizes inventory holding costs by receiving materials only when needed?",
                    options: ["Just-in-Time (JIT)", "Mass Stockpiling", "Blind Buffering", "Seasonal Hoarding"],
                    answerIndex: 0,
                    explanation: "Just-in-Time synchronizes supplier deliveries with production demand to cut inventory waste."
                  },
                  {
                    id: "bus201-c2-mc2",
                    prompt: "In Maslow's hierarchy of needs, which level sits at the top?",
                    options: ["Safety needs", "Physiological needs", "Self-actualization", "Social belonging"],
                    answerIndex: 2,
                    explanation: "Self-actualization represents realizing one's full creative and personal potential."
                  },
                  {
                    id: "bus201-c2-mc3",
                    prompt: "A process step whose limited capacity constrains the throughput of the entire workflow is called a:",
                    options: ["Catalyst", "Bottleneck", "Dividend", "Matrix"],
                    answerIndex: 1,
                    explanation: "Total system output cannot exceed the throughput of its bottleneck step."
                  },
                  {
                    id: "bus201-c2-mc4",
                    prompt: "Which leadership style involves team members in decision-making before finalizing a choice?",
                    options: ["Autocratic", "Democratic / Participative", "Laissez-faire neglect", "Coercive"],
                    answerIndex: 1,
                    explanation: "Democratic leaders solicit input from team members, boosting buy-in and idea quality."
                  },
                  {
                    id: "bus201-c2-mc5",
                    prompt: "Six Sigma quality methodology primarily aims to:",
                    options: ["Increase product defects", "Reduce process variation and defects", "Eliminate customer surveys", "Double inventory size"],
                    answerIndex: 1,
                    explanation: "Six Sigma uses statistical tools (DMAIC) to reduce variation and defects."
                  }
                ],
                trueFalse: [
                  {
                    id: "bus201-c2-tf1",
                    prompt: "In Herzberg's Two-Factor Theory, adequate salary and safe working conditions are 'hygiene factors' that prevent dissatisfaction.",
                    answer: true,
                    explanation: "Hygiene factors prevent dissatisfaction, while motivators (achievement, recognition) drive active engagement."
                  },
                  {
                    id: "bus201-c2-tf2",
                    prompt: "Adding extra workers to a non-bottleneck step automatically increases overall factory output.",
                    answer: false,
                    explanation: "Improving a non-bottleneck simply creates extra waiting inventory before the bottleneck."
                  },
                  {
                    id: "bus201-c2-tf3",
                    prompt: "Continuous improvement (Kaizen) emphasizes small, ongoing process refinements by all staff.",
                    answer: true,
                    explanation: "Kaizen encourages regular incremental enhancements across every team."
                  },
                  {
                    id: "bus201-c2-tf4",
                    prompt: "Intrinsic motivation comes solely from external cash bonuses and threats of punishment.",
                    answer: false,
                    explanation: "Intrinsic motivation stems from internal interest, mastery, autonomy, and purpose."
                  },
                  {
                    id: "bus201-c2-tf5",
                    prompt: "Cross-functional teams bring together specialists from different departments to solve shared problems.",
                    answer: true,
                    explanation: "Combining engineering, marketing, and finance reduces handoff delays."
                  }
                ],
                matching: [
                  {
                    id: "bus201-c2-mat1",
                    prompt: "Match each Tuckman team development stage to its behavior.",
                    pairs: [
                      { left: "Forming", right: "Members get acquainted and clarify goals" },
                      { left: "Storming", right: "Roles and differing opinions spark conflict" },
                      { left: "Norming", right: "Shared rules and trust emerge" },
                      { left: "Performing", right: "High autonomy and cohesive delivery" }
                    ],
                    explanation: "Teams typically progress through Forming, Storming, Norming, and Performing."
                  },
                  {
                    id: "bus201-c2-mat2",
                    prompt: "Match each lean waste or quality concept to its meaning.",
                    pairs: [
                      { left: "Just-in-Time", right: "Produce/receive only as needed" },
                      { left: "Kaizen", right: "Ongoing incremental improvement" },
                      { left: "Bottleneck", right: "Capacity-limiting step in a process" },
                      { left: "Quality Assurance", right: "Preventing defects via process design" }
                    ],
                    explanation: "Lean operations remove non-value-adding waste while safeguarding quality."
                  },
                  {
                    id: "bus201-c2-mat3",
                    prompt: "Match each leadership style to when it fits best.",
                    pairs: [
                      { left: "Autocratic", right: "Urgent crisis requiring instant command" },
                      { left: "Democratic", right: "Complex problem needing team expertise" },
                      { left: "Transformational", right: "Inspiring major cultural/strategic change" },
                      { left: "Servant", right: "Empowering and unblocking team members" }
                    ],
                    explanation: "Effective leaders adapt style to context, urgency, and team maturity."
                  },
                  {
                    id: "bus201-c2-mat4",
                    prompt: "Match each motivation theory to its core idea.",
                    pairs: [
                      { left: "Maslow", right: "Five-tier hierarchy from survival to growth" },
                      { left: "Herzberg", right: "Hygiene factors vs motivators" },
                      { left: "McGregor Theory Y", right: "Employees are self-motivated and responsible" },
                      { left: "Expectancy Theory", right: "Effort depends on expected reward value" }
                    ],
                    explanation: "Motivation models explain what energizes and sustains employee effort."
                  },
                  {
                    id: "bus201-c2-mat5",
                    prompt: "Match each DMAIC phase in Six Sigma to its goal.",
                    pairs: [
                      { left: "Define", right: "Clarify problem and customer requirements" },
                      { left: "Measure", right: "Collect baseline process data" },
                      { left: "Analyze", right: "Identify root causes of defects" },
                      { left: "Control", right: "Sustain gains with monitoring" }
                    ],
                    explanation: "DMAIC (Define, Measure, Analyze, Improve, Control) structures data-driven quality improvement."
                  }
                ],
                fillBlank: [
                  {
                    id: "bus201-c2-fb1",
                    prompt: "The lean inventory approach abbreviated as JIT stands for ________.",
                    accepted: ["just-in-time", "just in time"],
                    explanation: "Just-in-Time reduces warehouse holding costs and exposes process issues."
                  },
                  {
                    id: "bus201-c2-fb2",
                    prompt: "The Japanese management philosophy of continuous small improvements is called ________.",
                    accepted: ["kaizen"],
                    explanation: "Kaizen literally means 'change for the better'."
                  },
                  {
                    id: "bus201-c2-fb3",
                    prompt: "In operations, the single slowest step restricting total output is the ________.",
                    accepted: ["bottleneck"],
                    explanation: "Throughput improvements must target the bottleneck first."
                  },
                  {
                    id: "bus201-c2-fb4",
                    prompt: "In Tuckman's model, the stage where team disagreements over roles surface is ________.",
                    accepted: ["storming"],
                    explanation: "Constructive conflict during Storming precedes healthy Norming."
                  },
                  {
                    id: "bus201-c2-fb5",
                    prompt: "Motivation driven by internal enjoyment and personal purpose is called ________ motivation.",
                    accepted: ["intrinsic"],
                    explanation: "Intrinsic motivation persists without constant external rewards."
                  }
                ],
                shortAnswer: [
                  {
                    id: "bus201-c2-sa1",
                    prompt: "Why must process improvement efforts focus first on the bottleneck?",
                    keywords: ["throughput", "capacity", "limit", "output", "slowest", "inventory"],
                    modelAnswer: "Because the bottleneck caps overall system throughput; speeding up other steps only builds idle work-in-process inventory.",
                    explanation: "Theory of Constraints prioritizes elevating the limiting constraint."
                  },
                  {
                    id: "bus201-c2-sa2",
                    prompt: "Distinguish between hygiene factors and motivators in Herzberg's theory.",
                    keywords: ["dissatisfaction", "satisfy", "pay", "conditions", "recognition", "growth"],
                    modelAnswer: "Hygiene factors (pay, safety, policy) prevent dissatisfaction when adequate, while motivators (achievement, recognition, growth) actively inspire higher performance.",
                    explanation: "Fixing hygiene alone removes complaints without creating engagement."
                  },
                  {
                    id: "bus201-c2-sa3",
                    prompt: "State one risk of relying purely on a Just-in-Time (JIT) supply chain.",
                    keywords: ["disruption", "delay", "shortage", "buffer", "supplier", "halt"],
                    modelAnswer: "With minimal safety stock, any supplier delay or transit disruption can quickly halt production.",
                    explanation: "Firms balance lean costs against supply-chain resilience."
                  },
                  {
                    id: "bus201-c2-sa4",
                    prompt: "When is participative/democratic leadership better than autocratic leadership?",
                    keywords: ["complex", "buy-in", "expertise", "ideas", "creative", "team"],
                    modelAnswer: "When decisions benefit from diverse team expertise and require strong employee buy-in rather than split-second emergency orders.",
                    explanation: "Involvement improves solution quality and commitment."
                  },
                  {
                    id: "bus201-c2-sa5",
                    prompt: "How does Total Quality Management (TQM) view responsibility for quality?",
                    keywords: ["everyone", "all", "every", "organization", "customer", "continuous"],
                    modelAnswer: "TQM treats quality as everyone's responsibility across the organization rather than only the final inspection department.",
                    explanation: "Building quality in early costs less than inspecting defects out later."
                  }
                ]
              }
            }
          ]
        },
        {
          id: "acc-204",
          code: "ACC-204",
          category: "Finance & Accounting",
          name: "Financial & Managerial Accounting",
          description: "Accounting equation, accrual reporting, cost behavior, and break-even analysis.",
          chapters: [
            {
              id: "acc204-ch1",
              title: "Chapter 1: Financial Statements & Double-Entry",
              description: "Balance sheet equation, debits/credits, and accrual accounting.",
              questions: {
                multipleChoice: [
                  {
                    id: "acc204-c1-mc1",
                    prompt: "Which formula represents the fundamental accounting equation on a Balance Sheet?",
                    options: [
                      "Assets = Liabilities + Equity",
                      "Revenue = Assets - Liabilities",
                      "Equity = Assets + Liabilities",
                      "Profit = Cash + Debt"
                    ],
                    answerIndex: 0,
                    explanation: "Resources owned (Assets) are financed by creditors (Liabilities) or owners (Equity)."
                  },
                  {
                    id: "acc204-c1-mc2",
                    prompt: "Which financial statement reports revenues and expenses over a period of time?",
                    options: ["Balance Sheet", "Income Statement", "Trial Ledger", "Depreciation Schedule"],
                    answerIndex: 1,
                    explanation: "The Income Statement measures profitability (Net Income = Revenues - Expenses) across a reporting period."
                  },
                  {
                    id: "acc204-c1-mc3",
                    prompt: "Under double-entry bookkeeping, increasing an Asset account is recorded as a:",
                    options: ["Debit", "Credit", "Write-off", "Accrual"],
                    answerIndex: 0,
                    explanation: "Asset accounts carry normal debit balances, so debits increase assets."
                  },
                  {
                    id: "acc204-c1-mc4",
                    prompt: "Which ratio measures a company's short-term liquidity using Current Assets / Current Liabilities?",
                    options: ["Debt-to-Equity Ratio", "Current Ratio", "Return on Equity", "Gross Margin"],
                    answerIndex: 1,
                    explanation: "The Current Ratio assesses whether short-term assets cover obligations due within one year."
                  },
                  {
                    id: "acc204-c1-mc5",
                    prompt: "Cash received from customers before goods are delivered is recorded initially as:",
                    options: ["Unearned Revenue (Liability)", "Operating Expense", "Common Stock", "Goodwill"],
                    answerIndex: 0,
                    explanation: "The company owes goods or services, creating an Unearned Revenue liability until earned."
                  }
                ],
                trueFalse: [
                  {
                    id: "acc204-c1-tf1",
                    prompt: "Under accrual accounting, revenue is recognized when earned even if cash has not yet been collected.",
                    answer: true,
                    explanation: "Accrual accounting matches economic activity to the period earned rather than cash timing."
                  },
                  {
                    id: "acc204-c1-tf2",
                    prompt: "A Balance Sheet reports financial performance across an entire fiscal year.",
                    answer: false,
                    explanation: "A Balance Sheet is a snapshot at a specific point in time; the Income Statement covers a period."
                  },
                  {
                    id: "acc204-c1-tf3",
                    prompt: "In every valid journal entry, total debits must equal total credits.",
                    answer: true,
                    explanation: "Balancing debits and credits preserves the accounting equation."
                  },
                  {
                    id: "acc204-c1-tf4",
                    prompt: "Depreciation of equipment is a direct cash outflow each month.",
                    answer: false,
                    explanation: "Depreciation allocates historical asset cost over its useful life and is a non-cash expense."
                  },
                  {
                    id: "acc204-c1-tf5",
                    prompt: "Net income increases Retained Earnings when dividends are zero.",
                    answer: true,
                    explanation: "Undistributed profits flow into Owner's/Stockholders' Equity via Retained Earnings."
                  }
                ],
                matching: [
                  {
                    id: "acc204-c1-mat1",
                    prompt: "Match each financial statement with what it shows.",
                    pairs: [
                      { left: "Balance Sheet", right: "Assets, liabilities, and equity at a date" },
                      { left: "Income Statement", right: "Revenues, expenses, and net profit over period" },
                      { left: "Cash Flow Statement", right: "Operating, investing, and financing cash" },
                      { left: "Retained Earnings", right: "Cumulative profit kept in the business" }
                    ],
                    explanation: "Together these statements summarize financial position, profitability, and cash movement."
                  },
                  {
                    id: "acc204-c1-mat2",
                    prompt: "Match each account type with its normal balance.",
                    pairs: [
                      { left: "Cash (Asset)", right: "Debit balance" },
                      { left: "Accounts Payable (Liability)", right: "Credit balance" },
                      { left: "Sales Revenue", right: "Credit balance" },
                      { left: "Rent Expense", right: "Debit balance" }
                    ],
                    explanation: "Assets and expenses increase with debits; liabilities, equity, and revenues increase with credits."
                  },
                  {
                    id: "acc204-c1-mat3",
                    prompt: "Match each balance sheet item to its category.",
                    pairs: [
                      { left: "Accounts Receivable", right: "Current Asset" },
                      { left: "Delivery Truck", right: "Long-term Fixed Asset" },
                      { left: "Bank Loan (5-year)", right: "Non-current Liability" },
                      { left: "Common Stock", right: "Shareholders' Equity" }
                    ],
                    explanation: "Classification reflects liquidity horizon and ownership vs creditor claims."
                  },
                  {
                    id: "acc204-c1-mat4",
                    prompt: "Match each accounting principle to its meaning.",
                    pairs: [
                      { left: "Matching Principle", right: "Record expenses in same period as related revenue" },
                      { left: "Historical Cost", right: "Record assets at original purchase price" },
                      { left: "Going Concern", right: "Assume business continues operating" },
                      { left: "Materiality", right: "Focus on items large enough to influence decisions" }
                    ],
                    explanation: "Core accounting principles ensure consistent, comparable reporting."
                  },
                  {
                    id: "acc204-c1-mat5",
                    prompt: "Match each cash flow section with an example transaction.",
                    pairs: [
                      { left: "Operating Cash Flow", right: "Cash collected from daily sales" },
                      { left: "Investing Cash Flow", right: "Purchasing factory machinery" },
                      { left: "Financing Cash Flow", right: "Issuing shares or repaying debt" },
                      { left: "Non-Cash Expense", right: "Annual depreciation charge" }
                    ],
                    explanation: "Separating cash flow sources helps investors assess core operational cash generation."
                  }
                ],
                fillBlank: [
                  {
                    id: "acc204-c1-fb1",
                    prompt: "In double-entry accounting, total debits must always equal total ________.",
                    accepted: ["credits", "credit"],
                    explanation: "Every transaction has equal debit and credit totals."
                  },
                  {
                    id: "acc204-c1-fb2",
                    prompt: "The accounting equation states: Assets = Liabilities + ________.",
                    accepted: ["equity", "owner's equity", "owners equity", "stockholders' equity"],
                    explanation: "Equity represents the residual claim on assets after liabilities."
                  },
                  {
                    id: "acc204-c1-fb3",
                    prompt: "Amounts owed to suppliers for goods bought on credit are recorded as Accounts ________.",
                    accepted: ["payable"],
                    explanation: "Accounts Payable is a current liability."
                  },
                  {
                    id: "acc204-c1-fb4",
                    prompt: "Gross Profit equals Sales Revenue minus Cost of Goods ________.",
                    accepted: ["sold"],
                    explanation: "COGS (Cost of Goods Sold) captures direct production or purchase costs of sold units."
                  },
                  {
                    id: "acc204-c1-fb5",
                    prompt: "The systematic allocation of a tangible asset's cost over its useful life is called ________.",
                    accepted: ["depreciation"],
                    explanation: "Depreciation matches long-lived asset cost to the periods that benefit from it."
                  }
                ],
                shortAnswer: [
                  {
                    id: "acc204-c1-sa1",
                    prompt: "Why does accrual accounting give a clearer picture of profitability than cash-basis accounting?",
                    keywords: ["earned", "incurred", "period", "match", "matching", "timing"],
                    modelAnswer: "Accrual accounting recognizes revenues when earned and expenses when incurred, matching performance to the correct period regardless of cash timing.",
                    explanation: "Cash timing can distort short-term profitability when credit sales or prepayments occur."
                  },
                  {
                    id: "acc204-c1-sa2",
                    prompt: "Explain why Profitable firms can still run out of cash.",
                    keywords: ["receivable", "inventory", "loan", "equipment", "cash flow", "credit"],
                    modelAnswer: "Profit includes non-cash credit sales (Accounts Receivable) while cash may be tied up in inventory, equipment purchases, or debt repayments.",
                    explanation: "Cash flow management is distinct from accrual net income."
                  },
                  {
                    id: "acc204-c1-sa3",
                    prompt: "What does a Current Ratio below 1.0 signal to analysts?",
                    keywords: ["current", "liabilities", "assets", "liquidity", "short-term", "pay"],
                    modelAnswer: "It indicates current liabilities exceed current assets, signaling potential difficulty paying short-term obligations on time.",
                    explanation: "Lenders watch liquidity ratios closely."
                  },
                  {
                    id: "acc204-c1-sa4",
                    prompt: "Why is Unearned Revenue classified as a liability instead of revenue?",
                    keywords: ["obligation", "owe", "deliver", "earned", "service", "future"],
                    modelAnswer: "Because the company has collected cash upfront and still owes goods or services in the future; it becomes revenue only when earned.",
                    explanation: "It settles once the obligation is fulfilled."
                  },
                  {
                    id: "acc204-c1-sa5",
                    prompt: "What is the purpose of a Trial Balance before preparing financial statements?",
                    keywords: ["debits", "credits", "equal", "balance", "error", "verify"],
                    modelAnswer: "A trial balance verifies that total debits equal total credits across all ledger accounts and helps spot posting errors.",
                    explanation: "It is an internal check prior to adjustments and statements."
                  }
                ]
              }
            },
            {
              id: "acc204-ch2",
              title: "Chapter 2: Cost Behavior & Break-Even Analysis",
              description: "Fixed vs variable costs, contribution margin, and CVP budgeting.",
              questions: {
                multipleChoice: [
                  {
                    id: "acc204-c2-mc1",
                    prompt: "How is Contribution Margin per unit calculated?",
                    options: [
                      "Selling price per unit - Variable cost per unit",
                      "Total revenue - Fixed costs",
                      "Fixed costs / Total units",
                      "Variable cost + Fixed cost"
                    ],
                    answerIndex: 0,
                    explanation: "Each unit's contribution margin pays toward fixed costs and then generates operating profit."
                  },
                  {
                    id: "acc204-c2-mc2",
                    prompt: "Which cost remains constant in total within the relevant range regardless of production volume?",
                    options: ["Direct materials", "Fixed cost (e.g., factory rent)", "Sales commission", "Packaging per unit"],
                    answerIndex: 1,
                    explanation: "Total fixed costs stay flat across normal capacity, so fixed cost per unit falls as volume rises."
                  },
                  {
                    id: "acc204-c2-mc3",
                    prompt: "At the break-even point, operating profit equals:",
                    options: ["Zero", "Total fixed costs", "Total revenue", "Contribution margin"],
                    answerIndex: 0,
                    explanation: "Break-even occurs when Total Revenue equals Total Costs (fixed + variable), leaving zero profit."
                  },
                  {
                    id: "acc204-c2-mc4",
                    prompt: "Break-even sales volume in units equals:",
                    options: [
                      "Fixed Costs / Contribution Margin per unit",
                      "Variable Costs / Selling Price",
                      "Total Sales / Fixed Costs",
                      "Profit * Variable Cost"
                    ],
                    answerIndex: 0,
                    explanation: "Dividing total fixed costs by each unit's contribution margin gives the exact unit count needed to cover fixed costs."
                  },
                  {
                    id: "acc204-c2-mc5",
                    prompt: "A cost that has already been incurred and cannot be recovered or changed by any future decision is a:",
                    options: ["Opportunity cost", "Sunk cost", "Variable cost", "Marginal cost"],
                    answerIndex: 1,
                    explanation: "Sunk costs are irrelevant to future incremental decision-making."
                  }
                ],
                trueFalse: [
                  {
                    id: "acc204-c2-tf1",
                    prompt: "As production volume increases within the relevant range, total variable cost increases proportionally.",
                    answer: true,
                    explanation: "Variable costs scale with units produced, while unit variable cost remains constant."
                  },
                  {
                    id: "acc204-c2-tf2",
                    prompt: "Sunk costs should heavily influence whether a company continues a failing project.",
                    answer: false,
                    explanation: "Decisions should evaluate future incremental revenues and costs, ignoring unrecoverable sunk costs."
                  },
                  {
                    id: "acc204-c2-tf3",
                    prompt: "Margin of Safety measures how far actual or budgeted sales exceed the break-even point.",
                    answer: true,
                    explanation: "A higher margin of safety indicates lower risk of slipping into a loss if demand dips."
                  },
                  {
                    id: "acc204-c2-tf4",
                    prompt: "Direct materials and direct labor are generally categorized as prime costs.",
                    answer: true,
                    explanation: "Prime Cost = Direct Materials + Direct Labor."
                  },
                  {
                    id: "acc204-c2-tf5",
                    prompt: "An unfavorable cost variance means actual spending was lower than budgeted spending.",
                    answer: false,
                    explanation: "An unfavorable cost variance occurs when actual cost exceeds the standard/budgeted cost."
                  }
                ],
                matching: [
                  {
                    id: "acc204-c2-mat1",
                    prompt: "Match each cost classification to an example.",
                    pairs: [
                      { left: "Fixed Cost", right: "Monthly warehouse lease" },
                      { left: "Variable Cost", right: "Raw material per unit produced" },
                      { left: "Mixed Cost", right: "Base utility fee plus per-kWh charge" },
                      { left: "Opportunity Cost", right: "Foregone benefit of next best alternative" }
                    ],
                    explanation: "Managerial accounting classifies costs by behavior and decision relevance."
                  },
                  {
                    id: "acc204-c2-mat2",
                    prompt: "Match each CVP metric to its formula or meaning.",
                    pairs: [
                      { left: "Contribution Margin", right: "Sales minus variable costs" },
                      { left: "Break-Even Units", right: "Fixed costs / unit contribution margin" },
                      { left: "Margin of Safety", right: "Actual sales minus break-even sales" },
                      { left: "Operating Leverage", right: "Proportion of fixed vs variable costs" }
                    ],
                    explanation: "Cost-Volume-Profit metrics help managers forecast profit sensitivity to volume changes."
                  },
                  {
                    id: "acc204-c2-mat3",
                    prompt: "Match each budgeting term to its purpose.",
                    pairs: [
                      { left: "Master Budget", right: "Comprehensive annual financial plan" },
                      { left: "Flexible Budget", right: "Adjusts budgeted costs for actual volume" },
                      { left: "Variance Analysis", right: "Explains gap between actual and budget" },
                      { left: "Cash Budget", right: "Forecasts monthly cash inflows and outflows" }
                    ],
                    explanation: "Flexible budgets enable fair performance comparison when sales volume differs from plan."
                  },
                  {
                    id: "acc204-c2-mat4",
                    prompt: "Match each manufacturing cost group to its components.",
                    pairs: [
                      { left: "Prime Cost", right: "Direct materials + Direct labor" },
                      { left: "Conversion Cost", right: "Direct labor + Manufacturing overhead" },
                      { left: "Product Cost", right: "Inventoried until units are sold" },
                      { left: "Period Cost", right: "Expensed immediately (e.g., admin salaries)" }
                    ],
                    explanation: "Product costs attach to inventory; period costs hit the income statement immediately."
                  },
                  {
                    id: "acc204-c2-mat5",
                    prompt: "Match each relevant-costing decision rule to its focus.",
                    pairs: [
                      { left: "Make vs Buy", right: "Compare avoidable internal cost vs supplier price" },
                      { left: "Special Order", right: "Accept if price exceeds incremental cost" },
                      { left: "Sunk Cost", right: "Past spending ignored in future choices" },
                      { left: "Constrained Resource", right: "Maximize contribution per bottleneck hour" }
                    ],
                    explanation: "Relevant costing focuses solely on future cash flows that differ between alternatives."
                  }
                ],
                fillBlank: [
                  {
                    id: "acc204-c2-fb1",
                    prompt: "The point where total revenue equals total cost and profit is zero is the ________ point.",
                    accepted: ["break-even", "breakeven", "break even"],
                    explanation: "At break-even, total contribution margin exactly equals total fixed costs."
                  },
                  {
                    id: "acc204-c2-fb2",
                    prompt: "Sales revenue minus total variable costs equals total ________ margin.",
                    accepted: ["contribution"],
                    explanation: "Contribution margin funds fixed expenses and profit."
                  },
                  {
                    id: "acc204-c2-fb3",
                    prompt: "An unrecoverable past expense that should not sway future choices is a ________ cost.",
                    accepted: ["sunk"],
                    explanation: "Sunk costs cannot be altered by current or future actions."
                  },
                  {
                    id: "acc204-c2-fb4",
                    prompt: "A budget that recalculates expected costs based on actual achieved activity volume is a ________ budget.",
                    accepted: ["flexible"],
                    explanation: "Flexible budgets isolate efficiency variances from volume variances."
                  },
                  {
                    id: "acc204-c2-fb5",
                    prompt: "Direct labor plus manufacturing overhead equals total ________ cost.",
                    accepted: ["conversion"],
                    explanation: "Conversion costs transform raw materials into finished goods."
                  }
                ],
                shortAnswer: [
                  {
                    id: "acc204-c2-sa1",
                    prompt: "Why should sunk costs be excluded from future business decisions?",
                    keywords: ["past", "unrecoverable", "change", "future", "irrelevant", "differ"],
                    modelAnswer: "Sunk costs occurred in the past and cannot be recovered or changed regardless of which alternative is chosen, making them irrelevant to future outcomes.",
                    explanation: "Good decisions compare only future incremental costs and benefits."
                  },
                  {
                    id: "acc204-c2-sa2",
                    prompt: "Explain how fixed cost per unit changes as production volume increases.",
                    keywords: ["decrease", "decreases", "falls", "spread", "lower", "more units"],
                    modelAnswer: "Fixed cost per unit decreases as production rises because the same total fixed cost is spread across more units.",
                    explanation: "This economies-of-scale effect boosts profit margins above break-even."
                  },
                  {
                    id: "acc204-c2-sa3",
                    prompt: "What is the value of a flexible budget compared to a static budget?",
                    keywords: ["actual", "volume", "fair", "compare", "adjust", "activity"],
                    modelAnswer: "A flexible budget adjusts expected costs for actual activity volume, allowing fair evaluation of cost control even when sales differ from initial forecasts.",
                    explanation: "Comparing actual variable costs at 12,000 units against a static 10,000-unit budget would be misleading."
                  },
                  {
                    id: "acc204-c2-sa4",
                    prompt: "How does a company with high operating leverage behave when sales fluctuate?",
                    keywords: ["fixed", "sensitive", "profit", "swing", "rise", "drop"],
                    modelAnswer: "Because fixed costs are high relative to variable costs, small changes in sales produce large percentage swings in profit (both up and down).",
                    explanation: "Higher fixed costs raise break-even volume but magnify gains beyond it."
                  },
                  {
                    id: "acc204-c2-sa5",
                    prompt: "When facing a scarce machine-hour bottleneck, how should a firm prioritize products?",
                    keywords: ["contribution", "margin", "hour", "constraint", "bottleneck", "highest"],
                    modelAnswer: "Prioritize products with the highest contribution margin per constrained bottleneck hour rather than highest margin per unit.",
                    explanation: "Maximizing return per scarce resource unit yields maximum total profit."
                  }
                ]
              }
            }
          ]
        }
      ]
    }
  ]
};
