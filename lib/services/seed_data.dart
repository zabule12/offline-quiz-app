import 'package:sqflite/sqflite.dart';

/// Structured seed bundle used both for programmatic SQLite initialization
/// and fallback/reset flows.
class SeedOption {
  const SeedOption(this.text, {this.isCorrect = false});

  final String text;
  final bool isCorrect;
}

class SeedQuestion {
  const SeedQuestion({
    required this.text,
    required this.type,
    required this.difficulty,
    required this.explanation,
    this.hint,
    this.tags = const [],
    required this.options,
  });

  final String text;
  final String type;
  final String difficulty;
  final String explanation;
  final String? hint;
  final List<String> tags;
  final List<SeedOption> options;
}

class SeedChapter {
  const SeedChapter({
    required this.title,
    required this.description,
    required this.questions,
  });

  final String title;
  final String description;
  final List<SeedQuestion> questions;
}

class SeedSubject {
  const SeedSubject({
    required this.name,
    required this.departmentName,
    required this.courseCode,
    this.credits = 3,
    required this.description,
    required this.chapters,
  });

  final String name;
  final String departmentName;
  final String courseCode;
  final int credits;
  final String description;
  final List<SeedChapter> chapters;
}

/// University curriculum dataset organized across multiple departments & courses.
const List<SeedSubject> kUniversitySeedSubjects = [
  SeedSubject(
    name: 'Software Engineering',
    departmentName: 'Computer Science',
    courseCode: 'CS-301',
    credits: 3,
    description:
        'SDLC models, requirements engineering, architecture, and quality assurance.',
    chapters: [
      SeedChapter(
        title: 'Introduction to Software Engineering',
        description:
            'Core software processes, lifecycle models, and requirements analysis.',
        questions: [
          SeedQuestion(
            text:
                'Which software process model pairs each development phase directly with a corresponding testing phase, as illustrated in the diagram?',
            type: 'multiple_choice',
            difficulty: 'easy',
            explanation:
                'The V-Model (Verification and Validation model) maps requirements, system design, and module design on the left leg to acceptance, system, and unit testing on the right leg.',
            hint: 'Its shape resembles a letter of the alphabet.',
            tags: [
              'sdlc',
              'process-models',
              'media:assets/images/sdlc_v_model.png',
            ],
            options: [
              SeedOption('V-Model', isCorrect: true),
              SeedOption('Spiral Model'),
              SeedOption('Big Bang Model'),
              SeedOption('Code-and-Fix Model'),
            ],
          ),
          SeedQuestion(
            text:
                'In Agile Scrum, a sprint backlog can be freely modified by external stakeholders mid-sprint without consulting the team.',
            type: 'true_false',
            difficulty: 'easy',
            explanation:
                'False. Once a sprint begins, the sprint scope is protected by the Scrum Master and owned by the Developers so the team can meet its Sprint Goal.',
            hint: 'Think about sprint scope stability in Scrum.',
            tags: ['agile', 'scrum'],
            options: [
              SeedOption('True'),
              SeedOption('False', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'Arrange the classic Waterfall SDLC phases in chronological order from start to maintenance.',
            type: 'ordering',
            difficulty: 'medium',
            explanation:
                'The sequential Waterfall flow starts with Requirements Analysis, followed by System Design, Implementation, Verification/Testing, and Maintenance.',
            hint: 'You must understand what to build before designing or coding it.',
            tags: ['sdlc', 'waterfall'],
            options: [
              SeedOption('Requirements Analysis', isCorrect: true),
              SeedOption('System Design', isCorrect: true),
              SeedOption('Implementation', isCorrect: true),
              SeedOption('Testing & Verification', isCorrect: true),
              SeedOption('Deployment & Maintenance', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'Match each requirements engineering artifact or concept with its primary purpose.',
            type: 'matching',
            difficulty: 'medium',
            explanation:
                'SRS documents system requirements, Use Cases model actor interactions, Feasibility Study assesses viability, and Traceability links requirements to tests.',
            hint: 'Focus on what each document or technique is used to verify or describe.',
            tags: ['requirements', 'srs'],
            options: [
              SeedOption(
                'SRS Document => Formal specification of functional and non-functional requirements',
                isCorrect: true,
              ),
              SeedOption(
                'Use Case => Captures interactions between an actor and the system',
                isCorrect: true,
              ),
              SeedOption(
                'Feasibility Study => Evaluates technical, economic, and schedule viability',
                isCorrect: true,
              ),
              SeedOption(
                'Traceability Matrix => Links requirements to design and test cases',
                isCorrect: true,
              ),
            ],
          ),
          SeedQuestion(
            text:
                'In object-oriented design, bundling data and the methods that operate on that data within a single unit while restricting direct access is called ________.',
            type: 'fill_in_blank',
            difficulty: 'easy',
            explanation:
                'Encapsulation hides internal state behind a public interface, reducing coupling and protecting invariants.',
            hint: 'Starts with "e" and is one of the four pillars of OOP.',
            tags: ['oop', 'design'],
            options: [
              SeedOption('encapsulation', isCorrect: true),
              SeedOption('data encapsulation', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'Why is a clear Software Requirements Specification (SRS) critical before beginning system design?',
            type: 'short_answer',
            difficulty: 'medium',
            explanation:
                'An SRS establishes an agreed baseline of functional and non-functional expectations, preventing costly rework and scope ambiguity.',
            hint: 'Mention shared agreement, baseline, or avoiding costly rework.',
            tags: ['requirements', 'srs'],
            options: [
              SeedOption('baseline', isCorrect: true),
              SeedOption('rework', isCorrect: true),
              SeedOption('functional and non-functional', isCorrect: true),
              SeedOption('requirements', isCorrect: true),
            ],
          ),
        ],
      ),
      SeedChapter(
        title: 'Software Testing & Quality Assurance',
        description:
            'Verification vs validation, white-box/black-box testing, and regression.',
        questions: [
          SeedQuestion(
            text:
                'Which testing technique derives test cases solely from external specifications without inspecting internal source code?',
            type: 'multiple_choice',
            difficulty: 'easy',
            explanation:
                'Black-box testing treats the software under test as an opaque box, testing inputs and expected outputs against functional specifications.',
            hint: 'You cannot see inside the box.',
            tags: ['testing', 'black-box'],
            options: [
              SeedOption('Black-box testing', isCorrect: true),
              SeedOption('Mutation testing'),
              SeedOption('Branch coverage testing'),
              SeedOption('Static code analysis'),
            ],
          ),
          SeedQuestion(
            text:
                '100% statement coverage guarantees that all logical execution paths and edge cases in a program have been tested.',
            type: 'true_false',
            difficulty: 'hard',
            explanation:
                'False. Statement coverage only ensures every line executed at least once; it does not cover all branch combinations, loop iterations, or missing requirements.',
            hint: 'Consider an `if` statement without an `else` branch.',
            tags: ['testing', 'coverage'],
            options: [
              SeedOption('True'),
              SeedOption('False', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'Order the software testing pyramid levels from the fastest, most granular base to the slowest, broadest top.',
            type: 'ordering',
            difficulty: 'medium',
            explanation:
                'The test pyramid recommends many fast Unit Tests at the base, fewer Integration Tests in the middle, and selective End-to-End/UI Tests at the top.',
            hint: 'Smallest components come first; full user workflows come last.',
            tags: ['testing', 'pyramid'],
            options: [
              SeedOption('Unit Testing', isCorrect: true),
              SeedOption('Integration Testing', isCorrect: true),
              SeedOption('System Testing', isCorrect: true),
              SeedOption('Acceptance / End-to-End Testing', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'Re-running existing test suites after a code change to ensure previously working features still pass is called ________ testing.',
            type: 'fill_in_blank',
            difficulty: 'medium',
            explanation:
                'Regression testing catches unintended side effects introduced by bug fixes or new features.',
            hint: 'Think of preventing the software from regressing.',
            tags: ['testing', 'maintenance'],
            options: [
              SeedOption('regression', isCorrect: true),
              SeedOption('regression testing', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'Briefly explain the difference between software verification and software validation.',
            type: 'short_answer',
            difficulty: 'medium',
            explanation:
                'Verification checks whether we are building the product right (meets specifications), whereas validation checks whether we are building the right product (meets user needs).',
            hint: 'Mention "building the product right" vs "building the right product" or specs vs user needs.',
            tags: ['testing', 'qa'],
            options: [
              SeedOption('building the right product', isCorrect: true),
              SeedOption('meets user needs', isCorrect: true),
              SeedOption('specifications', isCorrect: true),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Data Structures & Algorithms',
    departmentName: 'Computer Science',
    courseCode: 'CS-201',
    credits: 4,
    description:
        'Asymptotic complexity, trees, graphs, sorting, and algorithmic paradigms.',
    chapters: [
      SeedChapter(
        title: 'Trees, Heaps & Graphs',
        description:
            'Binary search trees, traversals, priority heaps, and graph search.',
        questions: [
          SeedQuestion(
            text:
                'Looking at the Binary Search Tree diagram, which traversal visits the nodes in sorted ascending order?',
            type: 'multiple_choice',
            difficulty: 'easy',
            explanation:
                'An in-order traversal (Left → Root → Right) visits every node of a Binary Search Tree in non-decreasing sorted order.',
            hint: 'Left subtree first, then root, then right subtree.',
            tags: [
              'trees',
              'bst',
              'media:assets/images/bst_diagram.png',
            ],
            options: [
              SeedOption('In-order traversal', isCorrect: true),
              SeedOption('Pre-order traversal'),
              SeedOption('Post-order traversal'),
              SeedOption('Level-order traversal'),
            ],
          ),
          SeedQuestion(
            text:
                'Breadth-First Search (BFS) on an unweighted graph guarantees finding the shortest path (fewest edges) from the source vertex.',
            type: 'true_false',
            difficulty: 'medium',
            explanation:
                'True. BFS explores vertices level by level in order of edge distance from the source, so the first time it reaches a node is via a shortest unweighted path.',
            hint: 'BFS uses a FIFO queue to explore layer by layer.',
            tags: ['graphs', 'bfs'],
            options: [
              SeedOption('True', isCorrect: true),
              SeedOption('False'),
            ],
          ),
          SeedQuestion(
            text:
                'Match each graph or tree algorithm with the primary data structure it relies on.',
            type: 'matching',
            difficulty: 'medium',
            explanation:
                'BFS uses a Queue, DFS uses a Stack (or call stack), Dijkstra uses a Min-Heap/Priority Queue, and Kruskal uses Disjoint Set (Union-Find).',
            hint: 'Think about FIFO vs LIFO vs minimum extraction vs cycle detection.',
            tags: ['graphs', 'algorithms'],
            options: [
              SeedOption('Breadth-First Search => Queue', isCorrect: true),
              SeedOption('Depth-First Search => Stack', isCorrect: true),
              SeedOption(
                'Dijkstra Shortest Path => Priority Queue (Min-Heap)',
                isCorrect: true,
              ),
              SeedOption(
                'Kruskal MST => Disjoint Set (Union-Find)',
                isCorrect: true,
              ),
            ],
          ),
          SeedQuestion(
            text:
                'The worst-case time complexity of inserting into an unbalanced Binary Search Tree with n nodes is O(__).',
            type: 'fill_in_blank',
            difficulty: 'hard',
            explanation:
                'If keys are inserted in sorted order, an unbalanced BST degenerates into a linked list of height n, making lookup and insertion O(n).',
            hint: 'Enter the single variable inside O(...) when the tree becomes skewed.',
            tags: ['bst', 'complexity'],
            options: [
              SeedOption('n', isCorrect: true),
            ],
          ),
        ],
      ),
      SeedChapter(
        title: 'Sorting & Complexity Analysis',
        description:
            'Big-O notation, divide-and-conquer sorting, and stability.',
        questions: [
          SeedQuestion(
            text:
                'Which sorting algorithm guarantees O(n log n) worst-case time complexity and is stable?',
            type: 'multiple_choice',
            difficulty: 'medium',
            explanation:
                'Merge Sort always splits the array in half and merges in linear time, achieving O(n log n) in best, average, and worst cases while preserving relative order.',
            hint: 'It uses O(n) auxiliary space to merge sorted halves.',
            tags: ['sorting', 'divide-and-conquer'],
            options: [
              SeedOption('Merge Sort', isCorrect: true),
              SeedOption('Quick Sort'),
              SeedOption('Insertion Sort'),
              SeedOption('Selection Sort'),
            ],
          ),
          SeedQuestion(
            text:
                'Order these asymptotic time complexities from fastest (most efficient) to slowest for large n.',
            type: 'ordering',
            difficulty: 'easy',
            explanation:
                'Standard growth hierarchy: O(1) < O(log n) < O(n) < O(n log n) < O(n^2).',
            hint: 'Constant time is fastest; quadratic time is slowest here.',
            tags: ['complexity', 'big-o'],
            options: [
              SeedOption('O(1)', isCorrect: true),
              SeedOption('O(log n)', isCorrect: true),
              SeedOption('O(n)', isCorrect: true),
              SeedOption('O(n log n)', isCorrect: true),
              SeedOption('O(n^2)', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'In the average case, Quick Sort runs in O(n log n) time, but its worst-case complexity is O(n^2).',
            type: 'true_false',
            difficulty: 'easy',
            explanation:
                'True. Poor pivot choices (such as already sorted data with first-element pivot) produce unbalanced partitions yielding O(n^2).',
            hint: 'Think about unbalanced partitions.',
            tags: ['sorting', 'quicksort'],
            options: [
              SeedOption('True', isCorrect: true),
              SeedOption('False'),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Database Management Systems',
    departmentName: 'Computer Science',
    courseCode: 'CS-304',
    credits: 3,
    description:
        'Relational algebra, SQL queries, normalization, indexing, and ACID.',
    chapters: [
      SeedChapter(
        title: 'Relational Model & SQL',
        description:
            'Primary/foreign keys, joins, aggregation, and query execution.',
        questions: [
          SeedQuestion(
            text:
                'Which SQL clause filters grouped rows after an aggregate function like COUNT() or AVG() has been computed?',
            type: 'multiple_choice',
            difficulty: 'medium',
            explanation:
                'WHERE filters individual rows before grouping, whereas HAVING filters groups produced by GROUP BY.',
            hint: 'Used alongside GROUP BY.',
            tags: ['sql', 'aggregation'],
            options: [
              SeedOption('HAVING', isCorrect: true),
              SeedOption('WHERE'),
              SeedOption('ORDER BY'),
              SeedOption('DISTINCT'),
            ],
          ),
          SeedQuestion(
            text:
                'A foreign key column can reference a column in the same table (self-referencing relationship).',
            type: 'true_false',
            difficulty: 'medium',
            explanation:
                'True. Self-referencing foreign keys model hierarchies such as employees reporting to managers within the same Employees table.',
            hint: 'Consider an Employee table with a manager_id column.',
            tags: ['keys', 'relational-model'],
            options: [
              SeedOption('True', isCorrect: true),
              SeedOption('False'),
            ],
          ),
          SeedQuestion(
            text:
                'Arrange the logical SQL query evaluation order from the first clause processed by the engine to the last.',
            type: 'ordering',
            difficulty: 'hard',
            explanation:
                'SQL engines logically evaluate FROM first, filter rows with WHERE, group with GROUP BY, project columns with SELECT, and sort with ORDER BY.',
            hint: 'The engine must locate the tables before filtering or projecting columns.',
            tags: ['sql', 'query-execution'],
            options: [
              SeedOption('FROM', isCorrect: true),
              SeedOption('WHERE', isCorrect: true),
              SeedOption('GROUP BY', isCorrect: true),
              SeedOption('SELECT', isCorrect: true),
              SeedOption('ORDER BY', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'A ________ key uniquely identifies each row in a relational database table and cannot contain NULL values.',
            type: 'fill_in_blank',
            difficulty: 'easy',
            explanation:
                'Entity integrity requires every primary key to be unique and non-null.',
            hint: 'Two words? Just enter the first word: "primary".',
            tags: ['keys', 'sql'],
            options: [
              SeedOption('primary', isCorrect: true),
              SeedOption('primary key', isCorrect: true),
            ],
          ),
        ],
      ),
      SeedChapter(
        title: 'Normalization & Transactions',
        description: 'Normal forms (1NF-BCNF), ACID properties, and locking.',
        questions: [
          SeedQuestion(
            text:
                'Match each ACID transaction property with its guarantee.',
            type: 'matching',
            difficulty: 'medium',
            explanation:
                'Atomicity = all-or-nothing; Consistency = valid state transitions; Isolation = concurrent safety; Durability = persisted after commit.',
            hint: 'Break down the acronym A-C-I-D.',
            tags: ['acid', 'transactions'],
            options: [
              SeedOption(
                'Atomicity => Transaction executes completely or rolls back entirely',
                isCorrect: true,
              ),
              SeedOption(
                'Consistency => Preserves database invariants and constraints',
                isCorrect: true,
              ),
              SeedOption(
                'Isolation => Concurrent transactions do not interfere destructively',
                isCorrect: true,
              ),
              SeedOption(
                'Durability => Committed changes survive system crashes',
                isCorrect: true,
              ),
            ],
          ),
          SeedQuestion(
            text:
                'Which normal form eliminates transitive functional dependencies of non-key attributes on candidate keys?',
            type: 'multiple_choice',
            difficulty: 'hard',
            explanation:
                'Third Normal Form (3NF) requires 2NF plus no transitive dependencies of non-prime attributes on any superkey.',
            hint: 'Comes right after eliminating partial dependencies (2NF).',
            tags: ['normalization', '3nf'],
            options: [
              SeedOption('Third Normal Form (3NF)', isCorrect: true),
              SeedOption('First Normal Form (1NF)'),
              SeedOption('Second Normal Form (2NF)'),
              SeedOption('Unnormalized Form (0NF)'),
            ],
          ),
          SeedQuestion(
            text:
                'In one short phrase, why do relational databases use indexing (e.g., B+ Trees) on frequently queried columns?',
            type: 'short_answer',
            difficulty: 'easy',
            explanation:
                'Indexes accelerate data retrieval and query lookups by avoiding full table scans, at the cost of extra storage and slower writes.',
            hint: 'Think about query lookup speed vs full table scan.',
            tags: ['indexing', 'performance'],
            options: [
              SeedOption('faster lookup', isCorrect: true),
              SeedOption('speed up queries', isCorrect: true),
              SeedOption('avoid full table scan', isCorrect: true),
              SeedOption('fast retrieval', isCorrect: true),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Computer Networks',
    departmentName: 'Computer Science',
    courseCode: 'CS-312',
    credits: 3,
    description:
        'OSI/TCP-IP layered architectures, addressing, routing, and transport.',
    chapters: [
      SeedChapter(
        title: 'OSI & TCP/IP Layers',
        description: 'Encapsulation, protocols per layer, and addressing.',
        questions: [
          SeedQuestion(
            text:
                'At which OSI layer do IP routers forward packets based on logical network addresses?',
            type: 'multiple_choice',
            difficulty: 'easy',
            explanation:
                'Layer 3 (Network Layer) handles logical IP addressing and packet routing across interconnected networks.',
            hint: 'MAC addresses live at Layer 2; IP addresses live one layer above.',
            tags: ['osi', 'routing'],
            options: [
              SeedOption('Network Layer (Layer 3)', isCorrect: true),
              SeedOption('Data Link Layer (Layer 2)'),
              SeedOption('Transport Layer (Layer 4)'),
              SeedOption('Session Layer (Layer 5)'),
            ],
          ),
          SeedQuestion(
            text:
                'Order the TCP three-way handshake messages exchanged to establish a reliable connection.',
            type: 'ordering',
            difficulty: 'medium',
            explanation:
                'Client sends SYN, server responds with SYN-ACK, and client completes the handshake with ACK.',
            hint: 'Synchronize first, then acknowledge.',
            tags: ['tcp', 'handshake'],
            options: [
              SeedOption('Client sends SYN', isCorrect: true),
              SeedOption('Server replies SYN-ACK', isCorrect: true),
              SeedOption('Client sends ACK', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'UDP is connectionless and does not guarantee ordered delivery or retransmission of lost packets.',
            type: 'true_false',
            difficulty: 'easy',
            explanation:
                'True. UDP provides minimal best-effort datagram delivery with low overhead, suitable for DNS, streaming, and VoIP.',
            hint: 'Contrast UDP with TCP.',
            tags: ['udp', 'transport'],
            options: [
              SeedOption('True', isCorrect: true),
              SeedOption('False'),
            ],
          ),
          SeedQuestion(
            text:
                'The protocol that translates human-readable domain names into IP addresses is ________.',
            type: 'fill_in_blank',
            difficulty: 'easy',
            explanation:
                'DNS (Domain Name System) resolves domain names such as university.edu into IP addresses.',
            hint: 'Three-letter acronym starting with D.',
            tags: ['dns', 'application-layer'],
            options: [
              SeedOption('dns', isCorrect: true),
              SeedOption('domain name system', isCorrect: true),
            ],
          ),
        ],
      ),
      SeedChapter(
        title: 'Routing & Transport Protocols',
        description: 'Congestion control, HTTP/HTTPS, and subnetting.',
        questions: [
          SeedQuestion(
            text:
                'Match each standard application-layer protocol with its default TCP port number.',
            type: 'matching',
            difficulty: 'medium',
            explanation:
                'HTTP uses 80, HTTPS uses 443, SSH uses 22, and SMTP uses 25.',
            hint: 'Secure web traffic uses 443.',
            tags: ['ports', 'protocols'],
            options: [
              SeedOption('HTTP => Port 80', isCorrect: true),
              SeedOption('HTTPS => Port 443', isCorrect: true),
              SeedOption('SSH => Port 22', isCorrect: true),
              SeedOption('SMTP => Port 25', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'In CIDR notation, how many usable host IPv4 addresses exist in a /24 subnet?',
            type: 'multiple_choice',
            difficulty: 'medium',
            explanation:
                'A /24 subnet has 8 host bits (2^8 = 256 addresses), minus 2 reserved addresses (network and broadcast) = 254 usable hosts.',
            hint: 'Subtract network and broadcast addresses from 256.',
            tags: ['subnetting', 'ipv4'],
            options: [
              SeedOption('254', isCorrect: true),
              SeedOption('256'),
              SeedOption('255'),
              SeedOption('128'),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Operating Systems',
    departmentName: 'Computer Science',
    courseCode: 'CS-305',
    credits: 4,
    description:
        'Process scheduling, concurrency, deadlocks, and virtual memory.',
    chapters: [
      SeedChapter(
        title: 'Processes, Threads & Scheduling',
        description: 'CPU scheduling algorithms, context switches, and threads.',
        questions: [
          SeedQuestion(
            text:
                'Threads belonging to the same process share the same code, data, and heap memory segments.',
            type: 'true_false',
            difficulty: 'easy',
            explanation:
                'True. Threads share the parent process address space while maintaining separate registers and execution stacks.',
            hint: 'Each thread needs its own stack, but what about heap?',
            tags: ['threads', 'processes'],
            options: [
              SeedOption('True', isCorrect: true),
              SeedOption('False'),
            ],
          ),
          SeedQuestion(
            text:
                'Which CPU scheduling algorithm assigns each ready process a fixed time quantum in cyclic order?',
            type: 'multiple_choice',
            difficulty: 'easy',
            explanation:
                'Round Robin preempts the running process after one time quantum and places it at the back of the ready queue.',
            hint: 'Designed for fair time-sharing systems.',
            tags: ['scheduling', 'cpu'],
            options: [
              SeedOption('Round Robin', isCorrect: true),
              SeedOption('First-Come, First-Served'),
              SeedOption('Shortest Job First (non-preemptive)'),
              SeedOption('Priority Scheduling'),
            ],
          ),
          SeedQuestion(
            text:
                'A situation where two or more processes wait indefinitely for resources held by each other is called a ________.',
            type: 'fill_in_blank',
            difficulty: 'medium',
            explanation:
                'Deadlock occurs when mutual exclusion, hold-and-wait, no preemption, and circular wait all hold simultaneously.',
            hint: 'Starts with "d" and ends with "lock".',
            tags: ['deadlock', 'concurrency'],
            options: [
              SeedOption('deadlock', isCorrect: true),
            ],
          ),
          SeedQuestion(
            text:
                'What is a context switch in an operating system?',
            type: 'short_answer',
            difficulty: 'medium',
            explanation:
                'A context switch saves the CPU state (registers, program counter, PCB) of the currently running process/thread and restores the state of the next scheduled one.',
            hint: 'Mention saving and restoring process/CPU state.',
            tags: ['processes', 'cpu'],
            options: [
              SeedOption('saving and restoring', isCorrect: true),
              SeedOption('save state', isCorrect: true),
              SeedOption('process state', isCorrect: true),
              SeedOption('cpu state', isCorrect: true),
            ],
          ),
        ],
      ),
      SeedChapter(
        title: 'Memory Management & Virtual Memory',
        description: 'Paging, page faults, TLB, and replacement policies.',
        questions: [
          SeedQuestion(
            text:
                'Match each memory management component or concept with its role.',
            type: 'matching',
            difficulty: 'hard',
            explanation:
                'MMU translates virtual to physical addresses, TLB caches translations, Page Fault triggers disk loading, and Thrashing happens when paging dominates CPU work.',
            hint: 'Look for hardware translation cache vs excessive paging.',
            tags: ['virtual-memory', 'paging'],
            options: [
              SeedOption(
                'MMU => Translates virtual addresses to physical addresses',
                isCorrect: true,
              ),
              SeedOption(
                'TLB => High-speed cache for recent page table entries',
                isCorrect: true,
              ),
              SeedOption(
                'Page Fault => Trap raised when accessing a page not in RAM',
                isCorrect: true,
              ),
              SeedOption(
                'Thrashing => Excessive paging that degrades CPU utilization',
                isCorrect: true,
              ),
            ],
          ),
          SeedQuestion(
            text:
                'Which page replacement algorithm evicts the page that has not been used for the longest period of time?',
            type: 'multiple_choice',
            difficulty: 'medium',
            explanation:
                'LRU (Least Recently Used) approximates Belady optimal replacement using recent access history.',
            hint: 'Focuses on recent usage history.',
            tags: ['paging', 'replacement'],
            options: [
              SeedOption('Least Recently Used (LRU)', isCorrect: true),
              SeedOption('First-In, First-Out (FIFO)'),
              SeedOption('Random Replacement'),
              SeedOption('Most Recently Used (MRU)'),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Digital Logic & Circuits',
    departmentName: 'Electrical Engineering',
    courseCode: 'EE-202',
    credits: 3,
    description:
        'Boolean algebra, combinational logic gates, flip-flops, and sequential circuits.',
    chapters: [
      SeedChapter(
        title: 'Boolean Algebra & Logic Gates',
        description: 'Logic gates, truth tables, Karnaugh maps, and De Morgan laws.',
        questions: [
          SeedQuestion(
            text:
                'Which logic gate outputs LOW (0) if and only if all of its inputs are HIGH (1)?',
            type: 'multiple_choice',
            difficulty: 'easy',
            explanation:
                'A NAND gate is the negation of AND, outputting 0 only when all inputs are 1.',
            hint: 'Think of an AND gate followed by an inverter.',
            tags: ['logic-gates', 'boolean'],
            options: [
              SeedOption('NAND Gate', isCorrect: true),
              SeedOption('NOR Gate'),
              SeedOption('XOR Gate'),
              SeedOption('OR Gate'),
            ],
          ),
          SeedQuestion(
            text:
                'According to De Morgan’s theorem, (A · B)\' is logically equivalent to A\' + B\'.',
            type: 'true_false',
            difficulty: 'easy',
            explanation:
                'True. Complementing an AND expression turns it into the OR of the complemented literals.',
            hint: 'Break the bar and change the operator.',
            tags: ['boolean', 'de-morgan'],
            options: [
              SeedOption('True', isCorrect: true),
              SeedOption('False'),
            ],
          ),
          SeedQuestion(
            text:
                'A combinational circuit that selects one of many input signals and forwards it to a single output line is called a ________.',
            type: 'fill_in_blank',
            difficulty: 'medium',
            explanation:
                'A multiplexer (MUX) acts as a data selector controlled by select lines.',
            hint: 'Abbreviated as MUX.',
            tags: ['combinational', 'mux'],
            options: [
              SeedOption('multiplexer', isCorrect: true),
              SeedOption('mux', isCorrect: true),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Signals & Systems',
    departmentName: 'Electrical Engineering',
    courseCode: 'EE-305',
    credits: 4,
    description:
        'LTI systems, convolution, Fourier series, Laplace and Z-transforms.',
    chapters: [
      SeedChapter(
        title: 'LTI Systems & Frequency Analysis',
        description: 'Linearity, time-invariance, impulse response, and sampling.',
        questions: [
          SeedQuestion(
            text:
                'To avoid aliasing when sampling a band-limited signal with maximum frequency f_max, the sampling rate must exceed ________.',
            type: 'multiple_choice',
            difficulty: 'medium',
            explanation:
                'The Nyquist-Shannon sampling theorem requires f_s > 2 · f_max to reconstruct the signal without aliasing.',
            hint: 'Twice the highest frequency component.',
            tags: ['sampling', 'nyquist'],
            options: [
              SeedOption('2 · f_max (Nyquist rate)', isCorrect: true),
              SeedOption('0.5 · f_max'),
              SeedOption('f_max'),
              SeedOption('4 · f_max'),
            ],
          ),
          SeedQuestion(
            text:
                'Match each transform with its primary domain of application.',
            type: 'matching',
            difficulty: 'medium',
            explanation:
                'Continuous-time Fourier Transform maps time to frequency; Laplace handles continuous s-domain stability; Z-transform analyzes discrete-time systems.',
            hint: 'Match continuous vs discrete domains.',
            tags: ['transforms', 'signals'],
            options: [
              SeedOption(
                'Fourier Transform => Continuous-time frequency spectrum',
                isCorrect: true,
              ),
              SeedOption(
                'Laplace Transform => Continuous-time s-domain stability & transients',
                isCorrect: true,
              ),
              SeedOption(
                'Z-Transform => Discrete-time digital filter analysis',
                isCorrect: true,
              ),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Linear Algebra',
    departmentName: 'Mathematics',
    courseCode: 'MATH-201',
    credits: 3,
    description:
        'Vector spaces, matrix transformations, determinants, and eigenvalues.',
    chapters: [
      SeedChapter(
        title: 'Matrices & Eigenvalues',
        description: 'Rank, invertibility, determinants, and diagonalization.',
        questions: [
          SeedQuestion(
            text:
                'A square matrix A is invertible (non-singular) if and only if its determinant is non-zero.',
            type: 'true_false',
            difficulty: 'easy',
            explanation:
                'True. det(A) != 0 implies full rank, linearly independent columns, and the existence of A^-1.',
            hint: 'Think about dividing by det(A) in Cramer’s rule or adjugate formula.',
            tags: ['matrices', 'determinant'],
            options: [
              SeedOption('True', isCorrect: true),
              SeedOption('False'),
            ],
          ),
          SeedQuestion(
            text:
                'If Av = λv for a non-zero vector v, the scalar λ is called an ________ of matrix A.',
            type: 'fill_in_blank',
            difficulty: 'easy',
            explanation:
                'An eigenvalue λ scales its corresponding eigenvector v without changing its span direction.',
            hint: 'Starts with "eigen".',
            tags: ['eigenvalues', 'vectors'],
            options: [
              SeedOption('eigenvalue', isCorrect: true),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Discrete Mathematics',
    departmentName: 'Mathematics',
    courseCode: 'MATH-210',
    credits: 3,
    description:
        'Propositional logic, set theory, combinatorics, and graph proofs.',
    chapters: [
      SeedChapter(
        title: 'Logic, Sets & Relations',
        description: 'Truth tables, equivalence relations, and counting.',
        questions: [
          SeedQuestion(
            text:
                'Which three properties must a binary relation R on a set satisfy to be an equivalence relation?',
            type: 'multiple_choice',
            difficulty: 'medium',
            explanation:
                'An equivalence relation must be reflexive, symmetric, and transitive.',
            hint: 'Antisymmetry belongs to partial orders, not equivalence relations.',
            tags: ['relations', 'sets'],
            options: [
              SeedOption('Reflexive, Symmetric, and Transitive', isCorrect: true),
              SeedOption('Reflexive, Antisymmetric, and Transitive'),
              SeedOption('Irreflexive, Symmetric, and Bijective'),
              SeedOption('Injective, Surjective, and Transitive'),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Classical Mechanics',
    departmentName: 'Physics',
    courseCode: 'PHYS-101',
    credits: 4,
    description:
        'Kinematics, Newton’s laws, work-energy theorem, and conservation laws.',
    chapters: [
      SeedChapter(
        title: 'Newtonian Dynamics & Energy',
        description: 'Force, acceleration, kinetic/potential energy, and momentum.',
        questions: [
          SeedQuestion(
            text:
                'In an isolated system with zero external net force, total linear momentum remains constant.',
            type: 'true_false',
            difficulty: 'easy',
            explanation:
                'True. By Newton’s second and third laws, internal forces cancel in pairs, conserving total momentum.',
            hint: 'Law of conservation of momentum.',
            tags: ['momentum', 'newton'],
            options: [
              SeedOption('True', isCorrect: true),
              SeedOption('False'),
            ],
          ),
          SeedQuestion(
            text:
                'The SI unit of mechanical energy and work is the ________.',
            type: 'fill_in_blank',
            difficulty: 'easy',
            explanation:
                'One joule (J) equals one newton-meter of work.',
            hint: 'Named after James Prescott ____.',
            tags: ['energy', 'units'],
            options: [
              SeedOption('joule', isCorrect: true),
              SeedOption('joules', isCorrect: true),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Principles of Management & Finance',
    departmentName: 'Management',
    courseCode: 'MGT-204',
    credits: 3,
    description:
        'Organizational strategy, leadership, planning, and financial ratios.',
    chapters: [
      SeedChapter(
        title: 'Management Fundamentals & Strategy',
        description: 'Balance sheet identity, SWOT analysis, and cash flows.',
        questions: [
          SeedQuestion(
            text:
                'Which equation represents the fundamental accounting identity on a Balance Sheet?',
            type: 'multiple_choice',
            difficulty: 'easy',
            explanation:
                'Assets = Liabilities + Owner’s Equity must always balance on the balance sheet.',
            hint: 'What a company owns equals what it owes plus equity.',
            tags: ['accounting', 'balance-sheet'],
            options: [
              SeedOption('Assets = Liabilities + Equity', isCorrect: true),
              SeedOption('Revenue = Assets - Liabilities'),
              SeedOption('Equity = Assets + Liabilities'),
              SeedOption('Profit = Liabilities - Expenses'),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Strategic Operations Management',
    departmentName: 'Management',
    courseCode: 'MGT-310',
    credits: 3,
    description:
        'Supply chain coordination, lean production, and quality management.',
    chapters: [
      SeedChapter(
        title: 'Lean Operations & Quality',
        description: 'Just-in-time inventory, Six Sigma, and process bottlenecks.',
        questions: [
          SeedQuestion(
            text:
                'Which operations methodology aims to minimize inventory waste by receiving goods only as they are needed in production?',
            type: 'multiple_choice',
            difficulty: 'easy',
            explanation:
                'Just-in-Time (JIT) aligns raw-material orders directly with production schedules to cut holding costs.',
            hint: 'Abbreviated as JIT.',
            tags: ['operations', 'lean'],
            options: [
              SeedOption('Just-in-Time (JIT)', isCorrect: true),
              SeedOption('Batch Queue Buffering'),
              SeedOption('Waterfall Inventory'),
              SeedOption('Speculative Stockpiling'),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Financial Accounting',
    departmentName: 'Accounting',
    courseCode: 'ACC-201',
    credits: 3,
    description:
        'Double-entry bookkeeping, accrual basis, income statements, and balance sheets.',
    chapters: [
      SeedChapter(
        title: 'Double-Entry & Accrual Accounting',
        description: 'Debits, credits, trial balance, and revenue recognition.',
        questions: [
          SeedQuestion(
            text:
                'Under accrual accounting, revenue is recognized when it is earned rather than when cash is received.',
            type: 'true_false',
            difficulty: 'easy',
            explanation:
                'True. The revenue recognition principle records revenue in the period performance obligations are satisfied.',
            hint: 'Contrast cash-basis vs accrual-basis accounting.',
            tags: ['accrual', 'revenue'],
            options: [
              SeedOption('True', isCorrect: true),
              SeedOption('False'),
            ],
          ),
          SeedQuestion(
            text:
                'Every accounting transaction affects at least two accounts so that total debits always equal total ________.',
            type: 'fill_in_blank',
            difficulty: 'easy',
            explanation:
                'Double-entry bookkeeping keeps the accounting equation balanced by matching debits with credits.',
            hint: 'Opposite side of debit.',
            tags: ['bookkeeping', 'ledger'],
            options: [
              SeedOption('credits', isCorrect: true),
              SeedOption('credit', isCorrect: true),
            ],
          ),
        ],
      ),
    ],
  ),
  SeedSubject(
    name: 'Cost & Managerial Accounting',
    departmentName: 'Accounting',
    courseCode: 'ACC-205',
    credits: 3,
    description:
        'Break-even analysis, budgeting, variance analysis, and cost behavior.',
    chapters: [
      SeedChapter(
        title: 'Cost-Volume-Profit Analysis',
        description: 'Fixed vs variable costs and contribution margin.',
        questions: [
          SeedQuestion(
            text:
                'What is the contribution margin per unit?',
            type: 'multiple_choice',
            difficulty: 'medium',
            explanation:
                'Contribution Margin per unit = Selling Price per unit - Variable Cost per unit.',
            hint: 'Covers fixed costs after paying variable costs.',
            tags: ['cvp', 'costing'],
            options: [
              SeedOption(
                'Selling price per unit minus variable cost per unit',
                isCorrect: true,
              ),
              SeedOption('Total revenue minus fixed costs'),
              SeedOption('Fixed costs divided by total units'),
              SeedOption('Variable cost plus fixed cost'),
            ],
          ),
        ],
      ),
    ],
  ),
];

/// Seed definition for the normalized `Departments` table.
class SeedDepartmentDef {
  const SeedDepartmentDef({
    required this.name,
    required this.iconName,
    required this.description,
    required this.courseNames,
  });

  final String name;
  final String iconName;
  final String description;
  final List<String> courseNames;
}

const List<SeedDepartmentDef> kSeedDepartments = [
  SeedDepartmentDef(
    name: 'Computer Science',
    iconName: 'code',
    description: 'Algorithms, software design, databases, OS, and networks.',
    courseNames: [
      'Data Structures & Algorithms',
      'Software Engineering',
      'Database Management Systems',
      'Computer Networks',
      'Operating Systems',
    ],
  ),
  SeedDepartmentDef(
    name: 'Management',
    iconName: 'briefcase',
    description: 'Organizational strategy, leadership, and operations.',
    courseNames: [
      'Principles of Management & Finance',
      'Strategic Operations Management',
    ],
  ),
  SeedDepartmentDef(
    name: 'Accounting',
    iconName: 'calculator',
    description: 'Financial reporting, bookkeeping, and managerial costing.',
    courseNames: [
      'Financial Accounting',
      'Cost & Managerial Accounting',
    ],
  ),
  SeedDepartmentDef(
    name: 'Engineering',
    iconName: 'flask',
    description: 'Digital circuits, signals, and engineering mechanics.',
    courseNames: [
      'Digital Logic & Circuits',
      'Signals & Systems',
      'Classical Mechanics',
    ],
  ),
  SeedDepartmentDef(
    name: 'Electrical Engineering',
    iconName: 'electrical',
    description: 'Boolean logic, combinational hardware, and signal systems.',
    courseNames: [
      'Digital Logic & Circuits',
      'Signals & Systems',
    ],
  ),
  SeedDepartmentDef(
    name: 'Mathematics',
    iconName: 'functions',
    description: 'Linear algebra, discrete math, and formal proofs.',
    courseNames: [
      'Linear Algebra',
      'Discrete Mathematics',
    ],
  ),
];

/// Inserts missing university subjects/courses, departments, chapters, and questions into [db].
Future<void> seedDatabase(DatabaseExecutor db) async {
  final subjectIdByName = <String, int>{};

  for (final subject in kUniversitySeedSubjects) {
    final existing = await db.query(
      'Subjects',
      columns: ['id', 'department_name', 'course_code'],
      where: 'name = ?',
      whereArgs: [subject.name],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      final rowId = (existing.first['id'] as num?)?.toInt();
      if (rowId != null) {
        subjectIdByName[subject.name] = rowId;
        await db.update(
          'Subjects',
          {
            'department_name': subject.departmentName,
            'course_code': subject.courseCode,
            'credits': subject.credits,
          },
          where: 'id = ?',
          whereArgs: [rowId],
        );
        // Ensure any newly introduced chapters/questions (e.g., short_answer) are seeded.
        for (final chapter in subject.chapters) {
          final existingCh = await db.query(
            'Chapters',
            columns: ['id'],
            where: 'subject_id = ? AND title = ?',
            whereArgs: [rowId, chapter.title],
            limit: 1,
          );
          final int chapterId;
          if (existingCh.isNotEmpty) {
            chapterId = (existingCh.first['id'] as num).toInt();
          } else {
            chapterId = await db.insert('Chapters', {
              'subject_id': rowId,
              'title': chapter.title,
              'description': chapter.description,
            });
          }
          for (final question in chapter.questions) {
            final existingQ = await db.query(
              'Questions',
              columns: ['id'],
              where: 'chapter_id = ? AND question_text = ?',
              whereArgs: [chapterId, question.text],
              limit: 1,
            );
            if (existingQ.isEmpty) {
              final qId = await db.insert('Questions', {
                'chapter_id': chapterId,
                'question_text': question.text,
                'question_type': question.type,
                'difficulty': question.difficulty,
                'explanation': question.explanation,
                'hint_text': question.hint,
                'tags': question.tags.join(', '),
              });
              for (final opt in question.options) {
                await db.insert('Options', {
                  'question_id': qId,
                  'option_text': opt.text,
                  'is_correct': opt.isCorrect ? 1 : 0,
                });
              }
            }
          }
        }
      }
      continue;
    }

    final subjectId = await db.insert('Subjects', {
      'name': subject.name,
      'department_name': subject.departmentName,
      'course_code': subject.courseCode,
      'credits': subject.credits,
      'description': subject.description,
    });
    subjectIdByName[subject.name] = subjectId;

    for (final chapter in subject.chapters) {
      final chapterId = await db.insert('Chapters', {
        'subject_id': subjectId,
        'title': chapter.title,
        'description': chapter.description,
      });

      for (final question in chapter.questions) {
        final questionId = await db.insert('Questions', {
          'chapter_id': chapterId,
          'question_text': question.text,
          'question_type': question.type,
          'difficulty': question.difficulty,
          'explanation': question.explanation,
          'hint_text': question.hint,
          'tags': question.tags.join(', '),
        });

        for (final option in question.options) {
          await db.insert('Options', {
            'question_id': questionId,
            'option_text': option.text,
            'is_correct': option.isCorrect ? 1 : 0,
          });
        }
      }
    }
  }

  // Sync normalized Departments & Courses tables offline.
  final subjectByName = {
    for (final s in kUniversitySeedSubjects) s.name: s,
  };

  for (final dept in kSeedDepartments) {
    final existingDept = await db.query(
      'Departments',
      columns: ['id'],
      where: 'name = ?',
      whereArgs: [dept.name],
      limit: 1,
    );

    int deptId;
    if (existingDept.isNotEmpty) {
      deptId = (existingDept.first['id'] as num).toInt();
      await db.update(
        'Departments',
        {
          'icon_name': dept.iconName,
          'course_count': dept.courseNames.length,
          'description': dept.description,
        },
        where: 'id = ?',
        whereArgs: [deptId],
      );
    } else {
      deptId = await db.insert('Departments', {
        'name': dept.name,
        'icon_name': dept.iconName,
        'course_count': dept.courseNames.length,
        'description': dept.description,
      });
    }

    for (final courseName in dept.courseNames) {
      final seedCourse = subjectByName[courseName];
      final subjectId = subjectIdByName[courseName];
      if (seedCourse == null || subjectId == null) continue;

      final existingCourse = await db.query(
        'Courses',
        columns: ['id'],
        where: 'department_id = ? AND name = ?',
        whereArgs: [deptId, courseName],
        limit: 1,
      );
      if (existingCourse.isEmpty) {
        await db.insert('Courses', {
          'name': seedCourse.name,
          'code': seedCourse.courseCode,
          'description': seedCourse.description,
          'department_id': deptId,
          'subject_id': subjectId,
          'credits': seedCourse.credits,
        });
      }
    }
  }
}
