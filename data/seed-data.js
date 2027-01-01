/**
 * data/seed-data.js â€” ExamReady University Seed Content Pack (ES Module)
 * Contains 2 Departments, 4 Courses, 10 Chapters, and 300 rich questions
 * (6 questions per chapter for every one of the 5 separated question types).
 */
export const SEED_DATA = {
  "schemaVersion": 2,
  "packId": "examready-core-seed-v2",
  "updatedAt": "2026-12-21T00:00:00.000Z",
  "departments": [
    {
      "id": "dept-cs",
      "name": "Computer Science",
      "description": "Algorithms, data structures, software design, and engineering practices.",
      "icon": "code",
      "courses": [
        {
          "id": "cs-201",
          "code": "CS-201",
          "category": "Core Computing",
          "name": "Data Structures & Algorithms",
          "description": "Linear collections, trees, graphs, sorting, and asymptotic complexity.",
          "chapters": [
            {
              "id": "cs201-ch1",
              "title": "Chapter 1: Arrays, Stacks, Queues & Complexity",
              "description": "Big-O analysis, dynamic arrays, LIFO stacks, and FIFO queues.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "cs201-c1-mc1",
                    "prompt": "What is the time complexity of accessing an element by index in a contiguous array?",
                    "options": [
                      "O(1)",
                      "O(log n)",
                      "O(n)",
                      "O(n log n)"
                    ],
                    "answerIndex": 0,
                    "explanation": "Arrays store elements in contiguous memory, so address arithmetic computes any index in constant O(1) time.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-201",
                      "multipleChoice"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-mc2",
                    "prompt": "Which data structure strictly enforces Last-In, First-Out (LIFO) ordering?",
                    "options": [
                      "Queue",
                      "Stack",
                      "Hash Table",
                      "Min-Heap"
                    ],
                    "answerIndex": 1,
                    "explanation": "A stack pushes and pops from the same top end, ensuring the most recently added item is removed first.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "multipleChoice"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-mc3",
                    "prompt": "In a circular array queue of capacity N, which operation updates the rear index safely?",
                    "options": [
                      "(rear + 1) % N",
                      "(rear - 1) * N",
                      "rear / N",
                      "rear + N"
                    ],
                    "answerIndex": 0,
                    "explanation": "Modulo arithmetic wraps the rear index back to 0 when it reaches the end of the underlying array.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "multipleChoice"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-mc4",
                    "prompt": "What is the amortized time complexity of appending an element to a dynamically resizing array?",
                    "options": [
                      "O(n^2)",
                      "O(n)",
                      "O(1)",
                      "O(log n)"
                    ],
                    "answerIndex": 2,
                    "explanation": "Doubling capacity spreads occasional O(n) copy costs over many insertions, yielding O(1) amortized time.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-201",
                      "multipleChoice"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-mc5",
                    "prompt": "Which Big-O class grows slowest as input size n becomes very large?",
                    "options": [
                      "O(n)",
                      "O(n log n)",
                      "O(log n)",
                      "O(2^n)"
                    ],
                    "answerIndex": 2,
                    "explanation": "Logarithmic growth O(log n) increases by only 1 step each time the input size doubles.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "multipleChoice"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-mc6",
                    "prompt": "If an algorithm executes âˆ‘(i=1 to n) i = n(n+1)/2 operations, what is its tight asymptotic bound?",
                    "options": [
                      "Î˜(n)",
                      "Î˜(n logâ‚‚ n)",
                      "Î˜(nÂ²)",
                      "Î˜(2â¿)"
                    ],
                    "answerIndex": 2,
                    "difficulty": "hard",
                    "tags": [
                      "complexity",
                      "summation"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Expand n(n+1)/2 and focus on the highest-order term.",
                    "explanation": "n(n+1)/2 = Â½nÂ² + Â½n, whose dominant term grows quadratically as Î˜(nÂ²).",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "trueFalse": [
                  {
                    "id": "cs201-c1-tf1",
                    "prompt": "Inserting a new element at the beginning of a fixed array of size n requires O(n) time.",
                    "answer": true,
                    "explanation": "All n existing elements must be shifted one position to the right to make room at index 0.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-201",
                      "trueFalse"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-tf2",
                    "prompt": "A queue removes elements from the same end where new elements are inserted.",
                    "answer": false,
                    "explanation": "Queues follow FIFO: items enter at the rear (enqueue) and leave from the front (dequeue).",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "trueFalse"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-tf3",
                    "prompt": "In Big-O notation, constant multiplicative factors like 5n are dropped to write O(n).",
                    "answer": true,
                    "explanation": "Asymptotic notation captures growth rate up to constant factors for sufficiently large inputs.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "trueFalse"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-tf4",
                    "prompt": "Stack overflow occurs when attempting to pop an element from an empty stack.",
                    "answer": false,
                    "explanation": "Popping from an empty stack is stack underflow; stack overflow happens when pushing onto a full stack.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-201",
                      "trueFalse"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-tf5",
                    "prompt": "Function call frames in most programming languages are managed using a call stack.",
                    "answer": true,
                    "explanation": "Each call pushes an activation record onto the call stack and pops it upon return.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "trueFalse"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-tf6",
                    "prompt": "Evaluating a postfix (Reverse Polish Notation) expression requires O(n) time using a single stack and no parentheses.",
                    "answer": true,
                    "difficulty": "medium",
                    "tags": [
                      "stacks",
                      "expressions"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Consider how operands are pushed and operators pop two operands.",
                    "explanation": "Each token is scanned once, pushed or popped at most once in O(1), yielding O(n) total time.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "matching": [
                  {
                    "id": "cs201-c1-mat1",
                    "prompt": "Match each stack or queue operation with its standard meaning.",
                    "pairs": [
                      {
                        "left": "Push",
                        "right": "Insert element onto top of stack"
                      },
                      {
                        "left": "Pop",
                        "right": "Remove top element from stack"
                      },
                      {
                        "left": "Enqueue",
                        "right": "Add element at rear of queue"
                      },
                      {
                        "left": "Dequeue",
                        "right": "Remove element from front of queue"
                      }
                    ],
                    "explanation": "Push/Pop operate on the stack top; Enqueue/Dequeue operate on queue rear and front.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-201",
                      "matching"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-mat2",
                    "prompt": "Match each Big-O complexity with a typical operation.",
                    "pairs": [
                      {
                        "left": "O(1)",
                        "right": "Array index lookup"
                      },
                      {
                        "left": "O(log n)",
                        "right": "Binary search in sorted array"
                      },
                      {
                        "left": "O(n)",
                        "right": "Linear scan of unsorted list"
                      },
                      {
                        "left": "O(n^2)",
                        "right": "Comparing all pairs in nested loops"
                      }
                    ],
                    "explanation": "Recognizing standard algorithm complexity pairings helps analyze performance quickly.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "matching"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-mat3",
                    "prompt": "Match each linear data structure with its real-world analogy or use case.",
                    "pairs": [
                      {
                        "left": "Stack",
                        "right": "Browser back-button history"
                      },
                      {
                        "left": "Queue",
                        "right": "Printer job spooler"
                      },
                      {
                        "left": "Deque",
                        "right": "Insert and remove at both ends"
                      },
                      {
                        "left": "Dynamic Array",
                        "right": "Resizable list with random access"
                      }
                    ],
                    "explanation": "Each structure fits access patterns matching its insertion and removal endpoints.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "matching"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-mat4",
                    "prompt": "Match each asymptotic bound symbol to its formal role.",
                    "pairs": [
                      {
                        "left": "Big-O",
                        "right": "Asymptotic upper bound"
                      },
                      {
                        "left": "Big-Omega",
                        "right": "Asymptotic lower bound"
                      },
                      {
                        "left": "Big-Theta",
                        "right": "Tight asymptotic bound"
                      },
                      {
                        "left": "Amortized",
                        "right": "Average cost per operation over sequence"
                      }
                    ],
                    "explanation": "Big-O bounds worst-case growth from above, Omega from below, and Theta tightly.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-201",
                      "matching"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-mat5",
                    "prompt": "Match each linked list variant with its structural pointer layout.",
                    "pairs": [
                      {
                        "left": "Singly Linked List",
                        "right": "Node points only to next node"
                      },
                      {
                        "left": "Doubly Linked List",
                        "right": "Node stores next and previous pointers"
                      },
                      {
                        "left": "Circular Linked List",
                        "right": "Tail links back to head"
                      },
                      {
                        "left": "Sentinel Node",
                        "right": "Dummy boundary node simplifying edge cases"
                      }
                    ],
                    "explanation": "Extra pointers trade memory for bidirectional or wrap-around traversal.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "matching"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-mat6",
                    "prompt": "Match each linear structure operation with its worst-case complexity.",
                    "pairs": [
                      {
                        "left": "Array index lookup a[k]",
                        "right": "O(1)"
                      },
                      {
                        "left": "Singly-linked list tail search (no tail ptr)",
                        "right": "O(n)"
                      },
                      {
                        "left": "Binary search on sorted array",
                        "right": "O(logâ‚‚ n)"
                      },
                      {
                        "left": "Two nested 0..n loops",
                        "right": "O(nÂ²)"
                      }
                    ],
                    "difficulty": "hard",
                    "tags": [
                      "complexity",
                      "arrays",
                      "linked-list"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Contiguous indexing avoids traversal, while halving a sorted range takes logarithmic steps.",
                    "explanation": "Direct array indexing is O(1); linear scans are O(n); halving search space is O(logâ‚‚ n); nested full loops are O(nÂ²).",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "fillBlank": [
                  {
                    "id": "cs201-c1-fb1",
                    "prompt": "A queue follows the ________ scheduling principle, where the first element added is the first removed.",
                    "accepted": [
                      "FIFO",
                      "first-in, first-out",
                      "first in first out"
                    ],
                    "explanation": "FIFO stands for First-In, First-Out.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-201",
                      "fillBlank"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-fb2",
                    "prompt": "Inspecting the top element of a stack without removing it is called ________.",
                    "accepted": [
                      "peek",
                      "top"
                    ],
                    "explanation": "The peek (or top) operation reads the top value while leaving the stack unchanged.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "fillBlank"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-fb3",
                    "prompt": "In a singly linked list, the final node's next pointer holds ________ (or null).",
                    "accepted": [
                      "null",
                      "nil",
                      "none",
                      "nullptr"
                    ],
                    "explanation": "A null reference marks the end of a linear linked list.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "fillBlank"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-fb4",
                    "prompt": "Binary search requires the input array to be ________ beforehand.",
                    "accepted": [
                      "sorted",
                      "ordered"
                    ],
                    "explanation": "Halving the search interval only works when elements follow a sorted order.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-201",
                      "fillBlank"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-fb5",
                    "prompt": "The worst-case time complexity of searching for a value in an unsorted singly linked list of length n is O(__).",
                    "accepted": [
                      "n"
                    ],
                    "explanation": "In the worst case, every node must be visited sequentially, taking O(n) time.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "fillBlank"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-fb6",
                    "prompt": "For n = 1024 elements, binary search performs at most ___ comparisons (logâ‚‚ 1024 = ?).",
                    "accepted": [
                      "10",
                      "10.0",
                      "11"
                    ],
                    "tolerance": 0.5,
                    "difficulty": "medium",
                    "tags": [
                      "binary-search",
                      "logarithms"
                    ],
                    "examSource": "Quiz 2025",
                    "hint": "Compute 2 raised to what power equals 1024.",
                    "explanation": "2Â¹â° = 1024, so logâ‚‚(1024) = 10 halving steps.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "cs201-c1-sa1",
                    "prompt": "Why does deleting a middle node from an array take O(n) time whereas deleting a known node in a doubly linked list takes O(1)?",
                    "keywords": [
                      "shift",
                      "contiguous",
                      "pointer",
                      "pointers",
                      "relocate"
                    ],
                    "modelAnswer": "Arrays must shift all subsequent elements in contiguous memory, whereas a doubly linked list only updates its previous and next pointers.",
                    "explanation": "Pointer rewiring avoids moving elements in memory.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-201",
                      "shortAnswer"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-sa2",
                    "prompt": "Explain how a stack is used to check balanced parentheses in an expression.",
                    "keywords": [
                      "push",
                      "pop",
                      "opening",
                      "closing",
                      "match",
                      "empty"
                    ],
                    "modelAnswer": "Push each opening bracket onto the stack; on a closing bracket, pop and verify it matches; the expression is balanced if the stack ends empty.",
                    "explanation": "The innermost unclosed bracket must always match the next closing bracket (LIFO).",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "shortAnswer"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-sa3",
                    "prompt": "What does amortized O(1) insertion mean for a dynamic array?",
                    "keywords": [
                      "resize",
                      "doubling",
                      "average",
                      "sequence",
                      "cost",
                      "copy"
                    ],
                    "modelAnswer": "Although occasional capacity doubling copies take O(n) time, the average cost per insertion across a sequence of n appends remains O(1).",
                    "explanation": "Geometric resizing keeps total copying work linear in n.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "shortAnswer"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-sa4",
                    "prompt": "Contrast space complexity and time complexity in algorithm analysis.",
                    "keywords": [
                      "memory",
                      "space",
                      "operations",
                      "time",
                      "steps",
                      "runtime"
                    ],
                    "modelAnswer": "Time complexity measures how execution steps scale with input size, while space complexity measures auxiliary memory usage as input grows.",
                    "explanation": "Algorithms often trade extra memory for faster runtime or vice versa.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-201",
                      "shortAnswer"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-sa5",
                    "prompt": "Give one practical reason a circular buffer is preferred over a plain linear array for a fixed-size queue.",
                    "keywords": [
                      "wrap",
                      "reuse",
                      "shift",
                      "shifting",
                      "space",
                      "o(1)"
                    ],
                    "modelAnswer": "A circular buffer reuses freed front slots via wrap-around indices without shifting remaining elements on every dequeue.",
                    "explanation": "Both enqueue and dequeue remain O(1) with bounded memory.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "shortAnswer"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c1-sa6",
                    "prompt": "Explain why dynamic array doubling achieves O(1) amortized append time even though individual resizes cost O(n).",
                    "keywords": [
                      "double",
                      "amortized",
                      "copy",
                      "O(n)"
                    ],
                    "modelAnswer": "Although doubling copies n existing elements in O(n), those copies happen at exponentially spaced capacities (1, 2, 4, ..., n), so total copies across n appends are < 2n, averaging O(1) per append.",
                    "difficulty": "hard",
                    "tags": [
                      "arrays",
                      "amortized-analysis"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Think about the geometric sum 1 + 2 + 4 + ... + n.",
                    "explanation": "Amortized analysis spreads the rare O(n) resize work evenly across all O(n) cheap appends.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ]
              }
            },
            {
              "id": "cs201-ch2",
              "title": "Chapter 2: Trees, Graphs & Sorting",
              "description": "Binary search trees, BFS/DFS traversals, and O(n log n) sorting algorithms.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "cs201-c2-mc1",
                    "prompt": "Which traversal of a Binary Search Tree (BST) outputs keys in ascending sorted order?",
                    "options": [
                      "Pre-order",
                      "In-order",
                      "Post-order",
                      "Level-order"
                    ],
                    "answerIndex": 1,
                    "explanation": "In-order visits Left subtree, then Root, then Right subtree, yielding sorted BST keys.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-201",
                      "multipleChoice"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-mc2",
                    "prompt": "Which sorting algorithm guarantees O(n log n) worst-case time complexity and is stable?",
                    "options": [
                      "Quick Sort",
                      "Merge Sort",
                      "Selection Sort",
                      "Bubble Sort"
                    ],
                    "answerIndex": 1,
                    "explanation": "Merge Sort always divides in half and merges stably in O(n log n) time.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "multipleChoice"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-mc3",
                    "prompt": "Which data structure drives Breadth-First Search (BFS) on a graph?",
                    "options": [
                      "Stack",
                      "Queue",
                      "Trie",
                      "Disjoint Set"
                    ],
                    "answerIndex": 1,
                    "explanation": "BFS explores vertices level by level using a FIFO queue.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "multipleChoice"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-mc4",
                    "prompt": "In a min-heap, where is the smallest element always located?",
                    "options": [
                      "At the root",
                      "At the rightmost leaf",
                      "At the middle index",
                      "At any leaf"
                    ],
                    "answerIndex": 0,
                    "explanation": "The min-heap property requires every parent to be <= its children, placing the minimum at index 0.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-201",
                      "multipleChoice"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-mc5",
                    "prompt": "What is the maximum number of edges in a simple undirected graph with V vertices?",
                    "options": [
                      "V",
                      "V - 1",
                      "V(V - 1) / 2",
                      "2^V"
                    ],
                    "answerIndex": 2,
                    "explanation": "Every pair of distinct vertices can share at most one edge, giving C(V, 2) = V(V - 1) / 2.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "multipleChoice"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-mc6",
                    "prompt": "How many edges does a connected tree with V = 15 vertices always contain?",
                    "options": [
                      "14",
                      "15",
                      "16",
                      "30"
                    ],
                    "answerIndex": 0,
                    "difficulty": "easy",
                    "tags": [
                      "trees",
                      "graphs"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Every acyclic connected graph has V - 1 edges.",
                    "explanation": "Any tree with V vertices has exactly V âˆ’ 1 = 14 edges.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "trueFalse": [
                  {
                    "id": "cs201-c2-tf1",
                    "prompt": "Depth-First Search (DFS) can be implemented naturally with recursion or an explicit stack.",
                    "answer": true,
                    "explanation": "Recursion uses the system call stack, which behaves identically to an explicit stack.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-201",
                      "trueFalse"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-tf2",
                    "prompt": "Quick Sort has an average time complexity of O(n log n) and a worst-case complexity of O(n log n).",
                    "answer": false,
                    "explanation": "Quick Sort's worst-case complexity is O(n^2) when pivot choices repeatedly create unbalanced partitions.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "trueFalse"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-tf3",
                    "prompt": "Every connected undirected graph with V vertices and V - 1 edges is a tree.",
                    "answer": true,
                    "explanation": "A connected graph with V - 1 edges cannot contain any cycle, satisfying the definition of a tree.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "trueFalse"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-tf4",
                    "prompt": "Dijkstra's shortest path algorithm works correctly even when edges have negative weights.",
                    "answer": false,
                    "explanation": "Dijkstra assumes greedy settled distances never decrease; negative edges require Bellman-Ford.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-201",
                      "trueFalse"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-tf5",
                    "prompt": "An adjacency list uses O(V + E) space, making it efficient for sparse graphs.",
                    "answer": true,
                    "explanation": "Unlike an O(V^2) matrix, an adjacency list stores only existing edges.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "trueFalse"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-tf6",
                    "prompt": "Quicksort has O(n logâ‚‚ n) worst-case time complexity even when pivots are always the smallest element.",
                    "answer": false,
                    "difficulty": "medium",
                    "tags": [
                      "sorting",
                      "quicksort"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "What happens to partition sizes on an already-sorted input with naive first-element pivot?",
                    "explanation": "Consistently unbalanced partitions (size 0 and nâˆ’1) degrade Quicksort to Î˜(nÂ²) worst-case time.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "matching": [
                  {
                    "id": "cs201-c2-mat1",
                    "prompt": "Match each tree traversal with its visitation order.",
                    "pairs": [
                      {
                        "left": "Pre-order",
                        "right": "Root -> Left -> Right"
                      },
                      {
                        "left": "In-order",
                        "right": "Left -> Root -> Right"
                      },
                      {
                        "left": "Post-order",
                        "right": "Left -> Right -> Root"
                      },
                      {
                        "left": "Level-order",
                        "right": "Depth by depth using queue"
                      }
                    ],
                    "explanation": "The prefix (Pre/In/Post) indicates when the root node is visited relative to children.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-201",
                      "matching"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-mat2",
                    "prompt": "Match each graph algorithm with its primary purpose.",
                    "pairs": [
                      {
                        "left": "BFS",
                        "right": "Shortest path in unweighted graph"
                      },
                      {
                        "left": "Dijkstra",
                        "right": "Shortest path with non-negative weights"
                      },
                      {
                        "left": "Kruskal",
                        "right": "Minimum spanning tree via sorted edges"
                      },
                      {
                        "left": "Topological Sort",
                        "right": "Linear ordering of a DAG"
                      }
                    ],
                    "explanation": "Different graph problems pair with traversal, greedy MST, or DAG ordering strategies.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "matching"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-mat3",
                    "prompt": "Match each sorting algorithm with a defining property.",
                    "pairs": [
                      {
                        "left": "Merge Sort",
                        "right": "Stable O(n log n) with O(n) extra space"
                      },
                      {
                        "left": "Insertion Sort",
                        "right": "Fast O(n) on nearly sorted inputs"
                      },
                      {
                        "left": "Heap Sort",
                        "right": "In-place O(n log n) worst case"
                      },
                      {
                        "left": "Counting Sort",
                        "right": "Non-comparison linear time on small integers"
                      }
                    ],
                    "explanation": "Sorting choices balance stability, auxiliary memory, and input distribution.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "matching"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-mat4",
                    "prompt": "Match each tree concept to its definition.",
                    "pairs": [
                      {
                        "left": "Leaf Node",
                        "right": "Node with zero children"
                      },
                      {
                        "left": "Height",
                        "right": "Longest path from root to leaf"
                      },
                      {
                        "left": "Balanced BST",
                        "right": "Keeps height O(log n)"
                      },
                      {
                        "left": "Root",
                        "right": "Topmost node with no parent"
                      }
                    ],
                    "explanation": "Height bounds directly control search and insertion time in binary search trees.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-201",
                      "matching"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-mat5",
                    "prompt": "Match each graph representation to its trade-off.",
                    "pairs": [
                      {
                        "left": "Adjacency Matrix",
                        "right": "O(1) edge lookup, O(V^2) space"
                      },
                      {
                        "left": "Adjacency List",
                        "right": "O(V + E) space, fast neighbor iteration"
                      },
                      {
                        "left": "Edge List",
                        "right": "Simple list of (u, v, w) tuples"
                      },
                      {
                        "left": "Union-Find",
                        "right": "Tracks connected components efficiently"
                      }
                    ],
                    "explanation": "Dense graphs favor matrices while sparse graphs favor adjacency lists.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "matching"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-mat6",
                    "prompt": "Match each graph or tree property to its definition.",
                    "pairs": [
                      {
                        "left": "DAG",
                        "right": "Directed graph with zero cycles"
                      },
                      {
                        "left": "Spanning Tree",
                        "right": "Acyclic subgraph connecting all V vertices"
                      },
                      {
                        "left": "Balanced BST",
                        "right": "Maintains O(logâ‚‚ n) tree height"
                      },
                      {
                        "left": "In-order Traversal",
                        "right": "Visits BST nodes in ascending sorted order"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "trees",
                      "graphs"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Connect Left-Root-Right with sorted output in a BST.",
                    "explanation": "These core definitions distinguish DAGs, spanning trees, height-balanced BSTs, and in-order traversal.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "fillBlank": [
                  {
                    "id": "cs201-c2-fb1",
                    "prompt": "A directed graph containing no cycles is called a ________ (use the common 3-letter acronym).",
                    "accepted": [
                      "DAG",
                      "directed acyclic graph"
                    ],
                    "explanation": "DAG stands for Directed Acyclic Graph.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-201",
                      "fillBlank"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-fb2",
                    "prompt": "The worst-case search complexity of an unbalanced Binary Search Tree with n nodes is O(__).",
                    "accepted": [
                      "n"
                    ],
                    "explanation": "Inserting sorted keys creates a skewed chain of height n.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "fillBlank"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-fb3",
                    "prompt": "A sorting algorithm that preserves the relative order of equal keys is called ________.",
                    "accepted": [
                      "stable"
                    ],
                    "explanation": "Stability keeps equal-key elements in their original input order.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "fillBlank"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-fb4",
                    "prompt": "In Kruskal's algorithm, the ________ data structure detects whether adding an edge creates a cycle.",
                    "accepted": [
                      "union-find",
                      "disjoint set",
                      "disjoint-set"
                    ],
                    "explanation": "Disjoint Set (Union-Find) merges components and checks connectivity in nearly O(1) amortized time.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-201",
                      "fillBlank"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-fb5",
                    "prompt": "Building a binary heap from an unsorted array of n items takes O(__) time.",
                    "accepted": [
                      "n"
                    ],
                    "explanation": "Bottom-up heapify runs in linear O(n) time.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "fillBlank"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-fb6",
                    "prompt": "The worst-case time complexity of Merge Sort on an array of n items is O(___).",
                    "accepted": [
                      "n log n",
                      "nlogn",
                      "n log2 n",
                      "n logâ‚‚ n"
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "sorting",
                      "merge-sort"
                    ],
                    "examSource": "Final Exam 2024",
                    "hint": "Combine log n recursion levels with O(n) merge work per level.",
                    "explanation": "Merge Sort splits into halves logâ‚‚ n times and merges n elements at each level, yielding O(n log n).",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "cs201-c2-sa1",
                    "prompt": "Why does BFS find the shortest path in an unweighted graph while DFS does not?",
                    "keywords": [
                      "level",
                      "distance",
                      "queue",
                      "layer",
                      "first",
                      "edges"
                    ],
                    "modelAnswer": "BFS explores vertices in non-decreasing order of edge distance from the source (layer by layer), so the first visit to any vertex uses the fewest edges.",
                    "explanation": "DFS plunges down one branch before exploring closer neighbors.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-201",
                      "shortAnswer"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-sa2",
                    "prompt": "What problem do self-balancing trees like AVL or Red-Black trees solve?",
                    "keywords": [
                      "height",
                      "log",
                      "skewed",
                      "unbalanced",
                      "worst",
                      "balance"
                    ],
                    "modelAnswer": "They maintain O(log n) tree height via rotations so search, insert, and delete never degrade to O(n) on skewed inputs.",
                    "explanation": "Rotations rebalance subtrees after updates.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "shortAnswer"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-sa3",
                    "prompt": "When would you choose an adjacency list over an adjacency matrix?",
                    "keywords": [
                      "sparse",
                      "edges",
                      "memory",
                      "space",
                      "neighbors"
                    ],
                    "modelAnswer": "For sparse graphs with far fewer than V^2 edges, an adjacency list saves memory (O(V + E)) and iterates neighbors faster.",
                    "explanation": "Most real-world networks (roads, web links, dependencies) are sparse.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "shortAnswer"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-sa4",
                    "prompt": "Explain what a Minimum Spanning Tree (MST) of a weighted connected graph is.",
                    "keywords": [
                      "connects",
                      "vertices",
                      "minimum",
                      "weight",
                      "cycle",
                      "acyclic"
                    ],
                    "modelAnswer": "An MST is an acyclic subset of edges connecting all vertices with the smallest possible total edge weight.",
                    "explanation": "An MST always has exactly V - 1 edges.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-201",
                      "shortAnswer"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-sa5",
                    "prompt": "Briefly explain how Merge Sort applies divide-and-conquer.",
                    "keywords": [
                      "split",
                      "divide",
                      "half",
                      "recursively",
                      "merge",
                      "sorted"
                    ],
                    "modelAnswer": "Merge Sort splits the array into two halves, sorts each half recursively, and merges the two sorted halves in linear time.",
                    "explanation": "Log(n) split levels each do O(n) merge work.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-201",
                      "shortAnswer"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c2-sa6",
                    "prompt": "Contrast Depth-First Search (DFS) and Breadth-First Search (BFS) in terms of auxiliary data structure and shortest unweighted path guarantee.",
                    "keywords": [
                      "stack",
                      "queue",
                      "shortest",
                      "level"
                    ],
                    "modelAnswer": "DFS uses a stack (or recursion) to explore deep branches first and does not guarantee shortest paths; BFS uses a queue to explore level-by-level, guaranteeing the shortest path in unweighted graphs.",
                    "difficulty": "hard",
                    "tags": [
                      "graphs",
                      "bfs",
                      "dfs"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Mention stack vs. queue and level-order distance.",
                    "explanation": "BFS visits vertices in increasing edge-count order from the source, whereas DFS follows one path to exhaustion.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ]
              }
            },
            {
              "id": "cs201-ch3",
              "title": "Chapter 3: Hash Tables, Heaps & Dynamic Programming",
              "description": "Collision resolution, priority queues, memoization, and optimal substructure.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "cs201-c3-mc1",
                    "prompt": "What is the expected average-case time complexity of search, insert, and delete in a well-sized hash table?",
                    "options": [
                      "O(1)",
                      "O(logâ‚‚ n)",
                      "O(n)",
                      "O(n logâ‚‚ n)"
                    ],
                    "answerIndex": 0,
                    "difficulty": "easy",
                    "tags": [
                      "hashing",
                      "complexity"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "With a low load factor Î±, bucket chains stay constant length.",
                    "explanation": "Uniform hashing distributes keys evenly so expected operations run in O(1 + Î±) = O(1) time.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-mc2",
                    "prompt": "In an array-backed 0-indexed binary min-heap, where is the parent of node at index i (for i > 0) stored?",
                    "options": [
                      "floor((i âˆ’ 1) / 2)",
                      "2i + 1",
                      "i / 2",
                      "i âˆ’ 2"
                    ],
                    "answerIndex": 0,
                    "difficulty": "medium",
                    "tags": [
                      "heaps",
                      "priority-queue"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Left child is 2p + 1 and right child is 2p + 2.",
                    "explanation": "Inverting 2p + 1 and 2p + 2 yields floor((i âˆ’ 1) / 2) for the parent index.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-mc3",
                    "prompt": "Which two structural properties make a problem solvable via Dynamic Programming?",
                    "options": [
                      "Greedy choice and FIFO order",
                      "Optimal substructure and overlapping subproblems",
                      "Constant hashing and random pivots",
                      "Directed cycles and negative weights"
                    ],
                    "answerIndex": 1,
                    "difficulty": "medium",
                    "tags": [
                      "dynamic-programming"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "DP caches solutions to repeated subproblems that build optimal global answers.",
                    "explanation": "Overlapping subproblems motivate caching, while optimal substructure ensures local optima compose globally.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-mc4",
                    "prompt": "What is the time complexity of building a binary heap bottom-up from an unsorted array of n elements?",
                    "options": [
                      "O(n logâ‚‚ n)",
                      "O(n)",
                      "O(logâ‚‚ n)",
                      "O(nÂ²)"
                    ],
                    "answerIndex": 1,
                    "difficulty": "hard",
                    "tags": [
                      "heaps",
                      "build-heap"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Most nodes are near the bottom leaves and sift down very few levels.",
                    "explanation": "Floyd's bottom-up heapify sums n/2^h Â· h over heights, converging to Î˜(n) linear time.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-mc5",
                    "prompt": "Which collision-resolution strategy checks h(k), h(k)+1, h(k)+4, h(k)+9 ... to reduce primary clustering?",
                    "options": [
                      "Separate chaining",
                      "Linear probing",
                      "Quadratic probing",
                      "Merge hashing"
                    ],
                    "answerIndex": 2,
                    "difficulty": "medium",
                    "tags": [
                      "hashing",
                      "probing"
                    ],
                    "examSource": "Quiz 2025",
                    "hint": "Notice the step offsets 1Â², 2Â², 3Â².",
                    "explanation": "Quadratic probing advances by iÂ² slots per probe, avoiding linear probing's contiguous runs.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-mc6",
                    "prompt": "In 0/1 Knapsack with N items and capacity W, what is the standard bottom-up DP time complexity?",
                    "options": [
                      "O(N + W)",
                      "O(N Â· W)",
                      "O(N logâ‚‚ W)",
                      "O(2^N)"
                    ],
                    "answerIndex": 1,
                    "difficulty": "hard",
                    "tags": [
                      "dynamic-programming",
                      "knapsack"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Count the cells in the DP table indexed by item and remaining capacity.",
                    "explanation": "Filling an (N+1) Ã— (W+1) table in O(1) per cell takes O(N Â· W) pseudo-polynomial time.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "trueFalse": [
                  {
                    "id": "cs201-c3-tf1",
                    "prompt": "In a valid max-heap, every parent key is greater than or equal to its children's keys, though siblings need not be ordered.",
                    "answer": true,
                    "difficulty": "easy",
                    "tags": [
                      "heaps"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Heaps enforce partial vertical ordering, not horizontal sibling order.",
                    "explanation": "Heap order governs parent-child pairs only; left and right children may hold either relative order.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-tf2",
                    "prompt": "A hash table guarantees O(logâ‚‚ n) worst-case lookup even if a poor hash function maps all keys to the same bucket.",
                    "answer": false,
                    "difficulty": "medium",
                    "tags": [
                      "hashing"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Think about searching a single linked chain holding all n keys.",
                    "explanation": "When all n keys collide into one bucket, worst-case lookup degrades to O(n).",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-tf3",
                    "prompt": "Memoization implements top-down dynamic programming by caching recursive call results.",
                    "answer": true,
                    "difficulty": "easy",
                    "tags": [
                      "dynamic-programming",
                      "memoization"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Compare top-down memoization with bottom-up tabulation.",
                    "explanation": "Memoization stores answers on first computation and reuses cached outputs on repeated subproblem calls.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-tf4",
                    "prompt": "Extracting the minimum element from a binary min-heap of n nodes takes O(1) worst-case time including re-heapification.",
                    "answer": false,
                    "difficulty": "medium",
                    "tags": [
                      "heaps"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Reading the root is O(1), but what does removing it require?",
                    "explanation": "Peek is O(1), whereas extract-min sifts the replacement leaf down in O(logâ‚‚ n) time.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-tf5",
                    "prompt": "In open addressing, deleting a key directly by setting its slot to empty can break probes for keys inserted later.",
                    "answer": true,
                    "difficulty": "hard",
                    "tags": [
                      "hashing",
                      "open-addressing"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Why are tombstone markers needed in linear or quadratic probing?",
                    "explanation": "Leaving a bare empty slot terminates probe chains prematurely; tombstones preserve probe continuity.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-tf6",
                    "prompt": "Tabulation fills a DP table iteratively from base cases upward without recursion stack overhead.",
                    "answer": true,
                    "difficulty": "easy",
                    "tags": [
                      "dynamic-programming"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Bottom-up DP uses loops over dependencies.",
                    "explanation": "Iterative tabulation evaluates smaller subproblems before larger ones, avoiding recursion overhead.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "matching": [
                  {
                    "id": "cs201-c3-mat1",
                    "prompt": "Match each hashing concept to its definition.",
                    "pairs": [
                      {
                        "left": "Load Factor (Î±)",
                        "right": "Ratio of stored keys n to table slots m (n/m)"
                      },
                      {
                        "left": "Separate Chaining",
                        "right": "Stores colliding keys in bucket linked lists"
                      },
                      {
                        "left": "Tombstone Marker",
                        "right": "Marks deleted slots in open addressing"
                      },
                      {
                        "left": "Rehashing",
                        "right": "Resizes table and recomputes bucket indices"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "hashing"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Connect load factor to n/m and chaining to per-bucket lists.",
                    "explanation": "Hash table performance depends on controlling load factor Î± and resolving collisions cleanly.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-mat2",
                    "prompt": "Match each binary heap operation to its worst-case complexity.",
                    "pairs": [
                      {
                        "left": "Peek min/max root",
                        "right": "O(1)"
                      },
                      {
                        "left": "Insert with sift-up",
                        "right": "O(logâ‚‚ n)"
                      },
                      {
                        "left": "Extract root with sift-down",
                        "right": "O(logâ‚‚ n)"
                      },
                      {
                        "left": "Floyd's Build-Heap",
                        "right": "O(n)"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "heaps",
                      "complexity"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Only peeking skips tree height movement; bottom-up construction is linear.",
                    "explanation": "Heaps expose the extreme item in O(1) and maintain order in O(logâ‚‚ n) per insert/extract.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-mat3",
                    "prompt": "Match each dynamic programming strategy to its characteristic.",
                    "pairs": [
                      {
                        "left": "Memoization",
                        "right": "Top-down recursion with answer cache"
                      },
                      {
                        "left": "Tabulation",
                        "right": "Bottom-up iterative table filling"
                      },
                      {
                        "left": "Base Case",
                        "right": "Smallest trivial subproblem solved directly"
                      },
                      {
                        "left": "State Transition",
                        "right": "Recurrence linking larger states to smaller ones"
                      }
                    ],
                    "difficulty": "easy",
                    "tags": [
                      "dynamic-programming"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Transition equations express dp[i] using earlier dp values.",
                    "explanation": "DP formulations specify state meaning, base cases, and recurrence transitions.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-mat4",
                    "prompt": "Match each classic algorithm to the primary technique it relies on.",
                    "pairs": [
                      {
                        "left": "Longest Common Subsequence",
                        "right": "Dynamic Programming"
                      },
                      {
                        "left": "Dijkstra Shortest Path",
                        "right": "Priority Queue (Greedy)"
                      },
                      {
                        "left": "Heapsort",
                        "right": "In-place Max-Heap"
                      },
                      {
                        "left": "Two-Sum Lookup",
                        "right": "Hash Table"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "algorithms"
                    ],
                    "examSource": "Final Exam 2024",
                    "hint": "Heapsort builds a max-heap; Two-Sum checks complements in O(1) expected time.",
                    "explanation": "Choosing the right structure unlocks optimal asymptotic runtimes.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-mat5",
                    "prompt": "Match each collision side-effect to the probing method that causes or solves it.",
                    "pairs": [
                      {
                        "left": "Primary clustering",
                        "right": "Linear probing (+1 step)"
                      },
                      {
                        "left": "Secondary clustering",
                        "right": "Quadratic probing (shared probe sequence)"
                      },
                      {
                        "left": "Zero probing clusters",
                        "right": "Double hashing with key-dependent step"
                      },
                      {
                        "left": "Allows Î± > 1",
                        "right": "Separate chaining"
                      }
                    ],
                    "difficulty": "hard",
                    "tags": [
                      "hashing",
                      "probing"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Open addressing cannot hold more items than table slots (Î± â‰¤ 1).",
                    "explanation": "Separate chaining can exceed load factor 1, whereas open addressing uses probing.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-mat6",
                    "prompt": "Match each Fibonacci optimization approach to its runtime & space usage.",
                    "pairs": [
                      {
                        "left": "Naive recursion",
                        "right": "O(2â¿) time, O(n) stack"
                      },
                      {
                        "left": "Memoized array",
                        "right": "O(n) time, O(n) space"
                      },
                      {
                        "left": "Two rolling variables",
                        "right": "O(n) time, O(1) space"
                      },
                      {
                        "left": "Matrix exponentiation",
                        "right": "O(logâ‚‚ n) time"
                      }
                    ],
                    "difficulty": "hard",
                    "tags": [
                      "dynamic-programming",
                      "complexity"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Rolling variables keep only the last two states.",
                    "explanation": "Reducing redundant recursion and state storage cuts exponential time down to linear or logarithmic.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "fillBlank": [
                  {
                    "id": "cs201-c3-fb1",
                    "prompt": "If a hash table has capacity m = 50 and stores n = 35 keys, its load factor Î± equals ___.",
                    "accepted": [
                      "0.7",
                      "0.70",
                      ".7"
                    ],
                    "tolerance": 0.01,
                    "difficulty": "easy",
                    "tags": [
                      "hashing",
                      "load-factor"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Divide 35 by 50.",
                    "explanation": "Î± = n / m = 35 / 50 = 0.70.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-fb2",
                    "prompt": "In an array-backed 0-indexed binary heap, the left child of index 4 is at index ___.",
                    "accepted": [
                      "9",
                      "9.0"
                    ],
                    "tolerance": 0,
                    "difficulty": "medium",
                    "tags": [
                      "heaps"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Use 2i + 1 for 0-based indexing.",
                    "explanation": "Left child index = 2(4) + 1 = 9.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-fb3",
                    "prompt": "A data structure that removes the highest-priority item first rather than strictly FIFO is a ___ queue.",
                    "accepted": [
                      "priority"
                    ],
                    "difficulty": "easy",
                    "tags": [
                      "priority-queue",
                      "heaps"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Often implemented using a binary heap.",
                    "explanation": "Priority queues serve elements according to priority key rather than arrival order.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-fb4",
                    "prompt": "Top-down recursive dynamic programming with caching is called ___.",
                    "accepted": [
                      "memoization"
                    ],
                    "difficulty": "easy",
                    "tags": [
                      "dynamic-programming"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Starts with 'memo...'",
                    "explanation": "Memoization remembers computed subproblem values to skip redundant calls.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-fb5",
                    "prompt": "Two distinct keys mapping to the exact same hash bucket cause a hash ___.",
                    "accepted": [
                      "collision"
                    ],
                    "difficulty": "easy",
                    "tags": [
                      "hashing"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Resolved via chaining or open addressing.",
                    "explanation": "Collisions occur whenever h(kâ‚) = h(kâ‚‚) for kâ‚ â‰  kâ‚‚.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-fb6",
                    "prompt": "Heapsort sorts n items in O(n logâ‚‚ n) worst-case time using O(___) extra auxiliary space.",
                    "accepted": [
                      "1",
                      "O(1)"
                    ],
                    "difficulty": "hard",
                    "tags": [
                      "heapsort",
                      "complexity"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Heapsort rearranges elements in-place inside the input array.",
                    "explanation": "Because heapify operates in-place, heapsort needs only O(1) extra space.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "cs201-c3-sa1",
                    "prompt": "Explain what happens during rehashing when a hash table exceeds its maximum load factor threshold.",
                    "keywords": [
                      "allocate",
                      "larger",
                      "recompute",
                      "bucket"
                    ],
                    "modelAnswer": "A larger bucket array (often ~2Ã— capacity) is allocated, and every existing key's hash index is recomputed modulo the new table size so chains shrink and O(1) operations resume.",
                    "difficulty": "medium",
                    "tags": [
                      "hashing",
                      "rehashing"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Note why old modulo bucket indices cannot be kept unchanged.",
                    "explanation": "Expanding capacity alone isn't enough; modulo changes require re-inserting every key.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-sa2",
                    "prompt": "Compare Greedy algorithms and Dynamic Programming regarding how choices are made and reconsidered.",
                    "keywords": [
                      "greedy",
                      "subproblem",
                      "choice",
                      "optimal"
                    ],
                    "modelAnswer": "Greedy algorithms make one locally optimal choice without revisiting alternatives, whereas Dynamic Programming evaluates all overlapping subproblems before combining optimal solutions.",
                    "difficulty": "hard",
                    "tags": [
                      "dynamic-programming",
                      "greedy"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Does a greedy algorithm ever reconsider a past step?",
                    "explanation": "DP is broader and handles choices that depend on downstream subproblem trade-offs.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-sa3",
                    "prompt": "Describe why a binary heap is preferred over a sorted array for implementing a dynamic priority queue.",
                    "keywords": [
                      "insert",
                      "log",
                      "array",
                      "shift"
                    ],
                    "modelAnswer": "A sorted array shifts O(n) elements on insertion, whereas a binary heap supports both insertion and extract-min/max in O(logâ‚‚ n) while still allowing O(1) peek.",
                    "difficulty": "medium",
                    "tags": [
                      "heaps",
                      "priority-queue"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Compare insertion cost in a sorted array vs. sifting in a heap.",
                    "explanation": "Binary heaps balance O(log n) updates with O(1) top-element inspection.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-sa4",
                    "prompt": "What properties should a good general-purpose hash function satisfy?",
                    "keywords": [
                      "uniform",
                      "fast",
                      "deterministic",
                      "collision"
                    ],
                    "modelAnswer": "A good hash function is deterministic, fast to compute in O(1), and distributes keys uniformly across buckets to minimize collisions.",
                    "difficulty": "easy",
                    "tags": [
                      "hashing"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Think speed, determinism, and uniform distribution.",
                    "explanation": "Deterministic uniform hashing avoids hotspots and guarantees repeatable lookups.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-sa5",
                    "prompt": "How can space complexity often be reduced in bottom-up 2D Dynamic Programming tables?",
                    "keywords": [
                      "row",
                      "previous",
                      "rolling",
                      "space"
                    ],
                    "modelAnswer": "When row i depends only on row iâˆ’1, you can store just one or two rolling 1D arrays instead of the full 2D matrix, dropping space from O(NÂ·W) to O(W).",
                    "difficulty": "hard",
                    "tags": [
                      "dynamic-programming",
                      "optimization"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Observe which prior rows a recurrence actually reads.",
                    "explanation": "Rolling-row compression preserves correctness whenever dependencies only look one step back.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs201-c3-sa6",
                    "prompt": "Why do open-addressed hash tables require tombstones when deleting elements?",
                    "keywords": [
                      "probe",
                      "stop",
                      "deleted",
                      "search"
                    ],
                    "modelAnswer": "Leaving a slot empty breaks subsequent probe chains during search; a tombstone allows searches to continue probing past the deleted slot while letting future inserts reuse it.",
                    "difficulty": "medium",
                    "tags": [
                      "hashing",
                      "open-addressing"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Consider what stops a linear probe search loop.",
                    "explanation": "Tombstones decouple search termination from slot availability for future writes.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ]
              }
            }
          ]
        },
        {
          "id": "cs-301",
          "code": "CS-301",
          "category": "Systems & Design",
          "name": "Software Engineering",
          "description": "SDLC models, requirements engineering, design patterns, and QA testing.",
          "chapters": [
            {
              "id": "cs301-ch1",
              "title": "Chapter 1: SDLC & Requirements Engineering",
              "description": "Waterfall, Agile Scrum, SRS documents, and architectural modularity.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "cs301-c1-mc1",
                    "prompt": "Which SDLC model pairs each development phase directly with a corresponding testing level?",
                    "options": [
                      "Waterfall Model",
                      "V-Model",
                      "Big Bang Model",
                      "Code-and-Fix"
                    ],
                    "answerIndex": 1,
                    "explanation": "The V-Model maps requirements, architecture, and module design directly to acceptance, system, and unit tests.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-301",
                      "multipleChoice"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-mc2",
                    "prompt": "In Scrum, who prioritizes the Product Backlog based on stakeholder value?",
                    "options": [
                      "Scrum Master",
                      "Product Owner",
                      "QA Tester",
                      "Database Admin"
                    ],
                    "answerIndex": 1,
                    "explanation": "The Product Owner owns and orders the Product Backlog to maximize product value.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "multipleChoice"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-mc3",
                    "prompt": "Which requirement describes system response time, availability, or security?",
                    "options": [
                      "Functional requirement",
                      "Non-functional requirement",
                      "User story card",
                      "Syntax rule"
                    ],
                    "answerIndex": 1,
                    "explanation": "Non-functional requirements specify quality attributes and constraints such as latency and uptime.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "multipleChoice"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-mc4",
                    "prompt": "High cohesion paired with low coupling is desirable because it makes modules:",
                    "options": [
                      "Harder to test",
                      "Easier to maintain and reuse",
                      "Tightly dependent on globals",
                      "Slower to compile"
                    ],
                    "answerIndex": 1,
                    "explanation": "Focused responsibilities (high cohesion) and minimal interdependencies (low coupling) simplify change.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-301",
                      "multipleChoice"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-mc5",
                    "prompt": "Which diagram captures interactions between external actors and system use cases?",
                    "options": [
                      "Use Case Diagram",
                      "Memory Map",
                      "Gantt Chart",
                      "Truth Table"
                    ],
                    "answerIndex": 0,
                    "explanation": "UML Use Case diagrams show actors and the functional goals they accomplish with the system.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "multipleChoice"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-mc6",
                    "prompt": "Which Agile artifact holds the prioritized, evolving list of product features maintained by the Product Owner?",
                    "options": [
                      "Deployment Diagram",
                      "Product Backlog",
                      "Gantt Baseline",
                      "Test Harness"
                    ],
                    "answerIndex": 1,
                    "difficulty": "easy",
                    "tags": [
                      "agile",
                      "scrum"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Sprints pull high-priority items from this ordered queue.",
                    "explanation": "The Product Backlog is the single prioritized inventory of desired product capabilities and fixes.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "trueFalse": [
                  {
                    "id": "cs301-c1-tf1",
                    "prompt": "In Agile Scrum, external stakeholders may freely add extra scope mid-sprint without team agreement.",
                    "answer": false,
                    "explanation": "Sprint scope is protected during a sprint so the team can reliably deliver the Sprint Goal.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-301",
                      "trueFalse"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-tf2",
                    "prompt": "A Software Requirements Specification (SRS) should describe WHAT the system does rather than dictating low-level code syntax.",
                    "answer": true,
                    "explanation": "Requirements define observable behavior and constraints before implementation decisions.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "trueFalse"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-tf3",
                    "prompt": "The Waterfall model works best when requirements are volatile and expected to change weekly.",
                    "answer": false,
                    "explanation": "Iterative or Agile models handle changing requirements far better than sequential Waterfall.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "trueFalse"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-tf4",
                    "prompt": "A requirements traceability matrix links each requirement to its design elements and test cases.",
                    "answer": true,
                    "explanation": "Traceability ensures every requirement is implemented and verified.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-301",
                      "trueFalse"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-tf5",
                    "prompt": "Technical debt refers to extra future rework caused by choosing a quick shortcut over a clean design.",
                    "answer": true,
                    "explanation": "Accumulated shortcuts slow down future changes until refactored.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "trueFalse"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-tf6",
                    "prompt": "Non-functional requirements specify constraints such as latency â‰¤ 200 ms, availability, and security.",
                    "answer": true,
                    "difficulty": "easy",
                    "tags": [
                      "requirements",
                      "nfr"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Think quality attributes versus business actions.",
                    "explanation": "Non-functional requirements define quality attributes (performance, reliability, security) rather than specific user actions.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "matching": [
                  {
                    "id": "cs301-c1-mat1",
                    "prompt": "Match each Scrum role or artifact with its responsibility.",
                    "pairs": [
                      {
                        "left": "Product Owner",
                        "right": "Prioritizes Product Backlog"
                      },
                      {
                        "left": "Scrum Master",
                        "right": "Removes impediments and coaches team"
                      },
                      {
                        "left": "Sprint Backlog",
                        "right": "Selected work items for current sprint"
                      },
                      {
                        "left": "Retrospective",
                        "right": "Inspects process and plans improvements"
                      }
                    ],
                    "explanation": "Scrum separates product value ownership, process facilitation, and technical delivery.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-301",
                      "matching"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-mat2",
                    "prompt": "Match each SOLID principle letter to its core idea.",
                    "pairs": [
                      {
                        "left": "Single Responsibility",
                        "right": "One reason to change per class"
                      },
                      {
                        "left": "Open/Closed",
                        "right": "Open for extension, closed for modification"
                      },
                      {
                        "left": "Liskov Substitution",
                        "right": "Subtypes usable anywhere base type is expected"
                      },
                      {
                        "left": "Dependency Inversion",
                        "right": "Depend on abstractions, not concretions"
                      }
                    ],
                    "explanation": "SOLID principles guide maintainable object-oriented architecture.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "matching"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-mat3",
                    "prompt": "Match each feasibility dimension with what it evaluates.",
                    "pairs": [
                      {
                        "left": "Technical Feasibility",
                        "right": "Available tools, skills, and architecture"
                      },
                      {
                        "left": "Economic Feasibility",
                        "right": "Cost-benefit and ROI analysis"
                      },
                      {
                        "left": "Schedule Feasibility",
                        "right": "Ability to meet target deadlines"
                      },
                      {
                        "left": "Operational Feasibility",
                        "right": "User adoption and workflow fit"
                      }
                    ],
                    "explanation": "Feasibility studies verify viability across technical, financial, schedule, and operational axes.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "matching"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-mat4",
                    "prompt": "Match each SDLC process model to its key trait.",
                    "pairs": [
                      {
                        "left": "Waterfall",
                        "right": "Sequential phases with gated sign-off"
                      },
                      {
                        "left": "Spiral",
                        "right": "Risk-driven iterative cycles"
                      },
                      {
                        "left": "Agile",
                        "right": "Short timeboxed increments and feedback"
                      },
                      {
                        "left": "Prototyping",
                        "right": "Early mockups to clarify requirements"
                      }
                    ],
                    "explanation": "Choosing a lifecycle model depends on risk, requirement clarity, and delivery cadence.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-301",
                      "matching"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-mat5",
                    "prompt": "Match each requirement type with an example.",
                    "pairs": [
                      {
                        "left": "Functional",
                        "right": "Student submits quiz and views score"
                      },
                      {
                        "left": "Performance",
                        "right": "Quiz loads in under 300 ms"
                      },
                      {
                        "left": "Reliability",
                        "right": "Attempt saves safely if power drops"
                      },
                      {
                        "left": "Usability",
                        "right": "Clear labels and accessible contrast"
                      }
                    ],
                    "explanation": "Functional requirements describe features; non-functional requirements describe quality metrics.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "matching"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-mat6",
                    "prompt": "Match each Scrum ceremony to its primary objective.",
                    "pairs": [
                      {
                        "left": "Sprint Planning",
                        "right": "Select backlog items and commit to sprint goal"
                      },
                      {
                        "left": "Daily Stand-up",
                        "right": "15-minute sync on progress and blockers"
                      },
                      {
                        "left": "Sprint Review",
                        "right": "Demonstrate increment to stakeholders"
                      },
                      {
                        "left": "Sprint Retrospective",
                        "right": "Inspect team workflow for improvements"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "scrum",
                      "process"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Review focuses on the product increment; Retrospective focuses on team process.",
                    "explanation": "Scrum separates product inspection (Review) from process improvement (Retrospective).",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "fillBlank": [
                  {
                    "id": "cs301-c1-fb1",
                    "prompt": "The formal document specifying functional and non-functional requirements is abbreviated as ________.",
                    "accepted": [
                      "SRS",
                      "software requirements specification"
                    ],
                    "explanation": "SRS stands for Software Requirements Specification.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-301",
                      "fillBlank"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-fb2",
                    "prompt": "Hiding internal object state behind a public interface is called ________.",
                    "accepted": [
                      "encapsulation",
                      "data encapsulation"
                    ],
                    "explanation": "Encapsulation reduces coupling by protecting internal implementation details.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "fillBlank"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-fb3",
                    "prompt": "In Agile Scrum, a timeboxed development iteration (typically 1–4 weeks) is called a ________.",
                    "accepted": [
                      "sprint"
                    ],
                    "explanation": "A Sprint produces a potentially shippable increment.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "fillBlank"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-fb4",
                    "prompt": "The degree to which elements inside a single module belong together is called ________.",
                    "accepted": [
                      "cohesion"
                    ],
                    "explanation": "High cohesion keeps each module focused on one clear responsibility.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-301",
                      "fillBlank"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-fb5",
                    "prompt": "Improving internal code structure without changing external behavior is known as ________.",
                    "accepted": [
                      "refactoring",
                      "code refactoring"
                    ],
                    "explanation": "Refactoring cleans design and reduces technical debt while preserving functionality.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "fillBlank"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-fb6",
                    "prompt": "A brief user requirement formatted as 'As a [role], I want [goal], so that [benefit]' is a user ___.",
                    "accepted": [
                      "story",
                      "user story"
                    ],
                    "difficulty": "easy",
                    "tags": [
                      "agile",
                      "requirements"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Commonly written on cards during Agile planning.",
                    "explanation": "User stories capture role, intent, and business value concisely to spark conversation.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "cs301-c1-sa1",
                    "prompt": "Why do software engineers aim for low coupling and high cohesion?",
                    "keywords": [
                      "maintain",
                      "change",
                      "independent",
                      "reuse",
                      "understand",
                      "test"
                    ],
                    "modelAnswer": "High cohesion keeps modules focused and understandable, while low coupling minimizes ripple effects when one module changes or is tested.",
                    "explanation": "Modular boundaries lower maintenance cost and bug propagation.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-301",
                      "shortAnswer"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-sa2",
                    "prompt": "What is the main advantage of iterative Agile delivery over a single long Waterfall release?",
                    "keywords": [
                      "feedback",
                      "early",
                      "change",
                      "risk",
                      "incremental",
                      "adapt"
                    ],
                    "modelAnswer": "Frequent working increments gather early user feedback, adapt to changing needs, and surface integration risks early.",
                    "explanation": "Short feedback loops prevent building the wrong product.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "shortAnswer"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-sa3",
                    "prompt": "Distinguish between a functional requirement and a non-functional requirement.",
                    "keywords": [
                      "feature",
                      "behavior",
                      "quality",
                      "performance",
                      "constraint",
                      "how"
                    ],
                    "modelAnswer": "A functional requirement defines what behavior or feature the system provides, whereas a non-functional requirement specifies quality constraints like speed, security, or availability.",
                    "explanation": "Both must be verifiable during testing.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "shortAnswer"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-sa4",
                    "prompt": "Why is requirements validation performed before full implementation begins?",
                    "keywords": [
                      "cost",
                      "defect",
                      "rework",
                      "stakeholder",
                      "expectation",
                      "expensive"
                    ],
                    "modelAnswer": "Catching misunderstandings early avoids expensive rework during coding or after deployment.",
                    "explanation": "Fixing a requirements defect in production costs far more than fixing it in review.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-301",
                      "shortAnswer"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-sa5",
                    "prompt": "What is the purpose of a Sprint Retrospective?",
                    "keywords": [
                      "improve",
                      "process",
                      "team",
                      "reflect",
                      "action",
                      "better"
                    ],
                    "modelAnswer": "The team reflects on how the sprint went and identifies concrete process improvements for the next sprint.",
                    "explanation": "Retrospectives drive continuous team improvement.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "shortAnswer"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c1-sa6",
                    "prompt": "Why should requirements traceability be maintained from elicitation through testing?",
                    "keywords": [
                      "change",
                      "impact",
                      "test",
                      "coverage"
                    ],
                    "modelAnswer": "Traceability links requirements to design and test cases, enabling fast change-impact analysis and proving every requirement has verification coverage.",
                    "difficulty": "hard",
                    "tags": [
                      "traceability",
                      "requirements"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Consider what happens when a requirement changes late in a project.",
                    "explanation": "Bidirectional traceability prevents missed tests and exposes ripple effects of requirement changes.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ]
              }
            },
            {
              "id": "cs301-ch2",
              "title": "Chapter 2: Software Testing & Quality Assurance",
              "description": "Verification vs validation, black/white-box testing, and regression.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "cs301-c2-mc1",
                    "prompt": "Which testing technique derives test cases solely from external specifications without reading source code?",
                    "options": [
                      "White-box testing",
                      "Black-box testing",
                      "Branch coverage",
                      "Mutation testing"
                    ],
                    "answerIndex": 1,
                    "explanation": "Black-box testing treats the component as opaque and tests inputs vs expected outputs.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-301",
                      "multipleChoice"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-mc2",
                    "prompt": "Which test level verifies the interaction between two or more integrated modules?",
                    "options": [
                      "Unit testing",
                      "Integration testing",
                      "Smoke testing",
                      "Mutation testing"
                    ],
                    "answerIndex": 1,
                    "explanation": "Integration testing checks interfaces and data flow across combined modules.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "multipleChoice"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-mc3",
                    "prompt": "Boundary Value Analysis focuses test cases on:",
                    "options": [
                      "Random text strings",
                      "Edge values just below, at, and above limits",
                      "Only valid middle values",
                      "Code comments"
                    ],
                    "answerIndex": 1,
                    "explanation": "Off-by-one bugs cluster around range boundaries, making edge values high-yield test cases.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "multipleChoice"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-mc4",
                    "prompt": "In the testing pyramid, which layer should contain the largest number of fast automated tests?",
                    "options": [
                      "Manual UI tests",
                      "End-to-End tests",
                      "Unit tests",
                      "Beta tests"
                    ],
                    "answerIndex": 2,
                    "explanation": "Unit tests run in milliseconds and isolate bugs quickly, forming the wide base of the pyramid.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-301",
                      "multipleChoice"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-mc5",
                    "prompt": "Static analysis tools inspect software:",
                    "options": [
                      "Without executing the program",
                      "Only during production traffic",
                      "Only on mobile GPUs",
                      "By deleting tests"
                    ],
                    "answerIndex": 0,
                    "explanation": "Linters and type checkers detect defects by parsing source code without running it.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "multipleChoice"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-mc6",
                    "prompt": "If an integer input field validates ages 18 â‰¤ age â‰¤ 65, which boundary value set tests both edges rigorously?",
                    "options": [
                      "{17, 18, 65, 66}",
                      "{1, 50, 100}",
                      "{18, 25, 65}",
                      "{0, 65}"
                    ],
                    "answerIndex": 0,
                    "difficulty": "medium",
                    "tags": [
                      "testing",
                      "boundary-value"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Include values immediately below, on, and above both endpoints.",
                    "explanation": "Boundary value analysis tests just outside and right on lower/upper limits: 17, 18, 65, and 66.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "trueFalse": [
                  {
                    "id": "cs301-c2-tf1",
                    "prompt": "100% statement coverage guarantees that a program is completely bug-free.",
                    "answer": false,
                    "explanation": "Statement coverage can miss untested branches, boundary inputs, and missing requirements.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-301",
                      "trueFalse"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-tf2",
                    "prompt": "Regression testing re-runs existing tests after changes to ensure previously working features still pass.",
                    "answer": true,
                    "explanation": "Automated regression suites catch unintended side effects quickly.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "trueFalse"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-tf3",
                    "prompt": "A mock or stub replaces a slow external dependency so unit tests remain fast and deterministic.",
                    "answer": true,
                    "explanation": "Test doubles isolate the unit under test from databases or network services.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "trueFalse"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-tf4",
                    "prompt": "Acceptance testing is usually performed only on private helper functions.",
                    "answer": false,
                    "explanation": "Acceptance testing validates end-to-end user requirements against business criteria.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-301",
                      "trueFalse"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-tf5",
                    "prompt": "Exhaustive testing of every possible input combination is usually infeasible for non-trivial programs.",
                    "answer": true,
                    "explanation": "Input spaces explode combinatorially, so equivalence partitioning and boundary testing are used.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "trueFalse"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-tf6",
                    "prompt": "100% statement coverage guarantees that a module contains zero logic or missing-requirement bugs.",
                    "answer": false,
                    "difficulty": "medium",
                    "tags": [
                      "coverage",
                      "testing"
                    ],
                    "examSource": "Final Exam 2024",
                    "hint": "Can all lines run while missing a branch combination or omitted requirement?",
                    "explanation": "Statement coverage does not verify all branch paths, boundary values, or unimplemented requirements.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "matching": [
                  {
                    "id": "cs301-c2-mat1",
                    "prompt": "Match each test level with its primary scope.",
                    "pairs": [
                      {
                        "left": "Unit Test",
                        "right": "Single function or class in isolation"
                      },
                      {
                        "left": "Integration Test",
                        "right": "Interaction between collaborating modules"
                      },
                      {
                        "left": "System Test",
                        "right": "Complete integrated application"
                      },
                      {
                        "left": "Acceptance Test",
                        "right": "Readiness against user requirements"
                      }
                    ],
                    "explanation": "Test levels progress from fine-grained code units to full stakeholder validation.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-301",
                      "matching"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-mat2",
                    "prompt": "Match each testing concept with its description.",
                    "pairs": [
                      {
                        "left": "Verification",
                        "right": "Building the product right (meets specs)"
                      },
                      {
                        "left": "Validation",
                        "right": "Building the right product (meets user needs)"
                      },
                      {
                        "left": "Regression",
                        "right": "Re-testing after edits to catch breakage"
                      },
                      {
                        "left": "Code Coverage",
                        "right": "Metric of lines or branches executed"
                      }
                    ],
                    "explanation": "Verification checks conformance to specs while validation checks real user fit.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "matching"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-mat3",
                    "prompt": "Match each test design technique with how it chooses inputs.",
                    "pairs": [
                      {
                        "left": "Equivalence Partitioning",
                        "right": "Groups inputs that behave similarly"
                      },
                      {
                        "left": "Boundary Value Analysis",
                        "right": "Tests min, max, and adjacent values"
                      },
                      {
                        "left": "Branch Testing",
                        "right": "Exercises true and false paths"
                      },
                      {
                        "left": "Smoke Testing",
                        "right": "Quick sanity check of core startup"
                      }
                    ],
                    "explanation": "Systematic test design maximizes defect detection with fewer redundant cases.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "matching"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-mat4",
                    "prompt": "Match each test double with its behavior.",
                    "pairs": [
                      {
                        "left": "Stub",
                        "right": "Returns canned answers to calls"
                      },
                      {
                        "left": "Mock",
                        "right": "Verifies expected interactions/calls"
                      },
                      {
                        "left": "Fake",
                        "right": "Working lightweight in-memory implementation"
                      },
                      {
                        "left": "Spy",
                        "right": "Records calls made to real or wrapped object"
                      }
                    ],
                    "explanation": "Test doubles enable fast, offline, deterministic testing.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-301",
                      "matching"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-mat5",
                    "prompt": "Match each defect-related term with its definition.",
                    "pairs": [
                      {
                        "left": "Error",
                        "right": "Human mistake made while coding"
                      },
                      {
                        "left": "Fault (Bug)",
                        "right": "Flaw inside source code"
                      },
                      {
                        "left": "Failure",
                        "right": "Incorrect observable behavior at runtime"
                      },
                      {
                        "left": "Root Cause",
                        "right": "Underlying reason defect occurred"
                      }
                    ],
                    "explanation": "An error creates a fault in code, which may manifest as a runtime failure.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "matching"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-mat6",
                    "prompt": "Match each verification/validation concept to its description.",
                    "pairs": [
                      {
                        "left": "Test Double / Mock",
                        "right": "Simulates external dependency during unit tests"
                      },
                      {
                        "left": "Mutation Testing",
                        "right": "Injects small code faults to test suite quality"
                      },
                      {
                        "left": "Smoke Test",
                        "right": "Quick sanity check on critical paths after build"
                      },
                      {
                        "left": "Static Analysis",
                        "right": "Inspects source code without executing it"
                      }
                    ],
                    "difficulty": "hard",
                    "tags": [
                      "qa",
                      "testing"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Static means no execution; smoke checks basic build stability.",
                    "explanation": "Mocks isolate units, mutation measures suite sensitivity, smoke tests gate builds, and static analysis inspects code.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "fillBlank": [
                  {
                    "id": "cs301-c2-fb1",
                    "prompt": "Testing internal paths, branches, and conditions using source code knowledge is called ________ testing.",
                    "accepted": [
                      "white-box",
                      "white box",
                      "glass-box",
                      "structural"
                    ],
                    "explanation": "White-box testing inspects internal control flow.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-301",
                      "fillBlank"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-fb2",
                    "prompt": "The practice of writing a failing automated test before implementing the production code is called ________.",
                    "accepted": [
                      "TDD",
                      "test-driven development",
                      "test driven development"
                    ],
                    "explanation": "TDD follows Red -> Green -> Refactor cycles.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "fillBlank"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-fb3",
                    "prompt": "Re-running tests after a bug fix to ensure nothing else broke is called ________ testing.",
                    "accepted": [
                      "regression",
                      "regression testing"
                    ],
                    "explanation": "Regression tests guard existing functionality.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "fillBlank"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-fb4",
                    "prompt": "A lightweight in-memory database used in unit tests instead of production SQLite is a test ________.",
                    "accepted": [
                      "fake"
                    ],
                    "explanation": "A fake provides a working simplified implementation for testing.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-301",
                      "fillBlank"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-fb5",
                    "prompt": "Dividing an input range into valid and invalid groups that behave identically is called equivalence ________.",
                    "accepted": [
                      "partitioning",
                      "classes"
                    ],
                    "explanation": "Equivalence partitioning avoids redundant test cases inside the same class.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "fillBlank"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-fb6",
                    "prompt": "Testing whether the system meets customer needs ('Are we building the right product?') is called ___.",
                    "accepted": [
                      "validation"
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "verification",
                      "validation"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Contrast verification ('building the product right') with V_____.",
                    "explanation": "Validation checks fitness for customer purpose, while verification checks conformance to specs.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "cs301-c2-sa1",
                    "prompt": "Explain the difference between software verification and software validation.",
                    "keywords": [
                      "right",
                      "spec",
                      "specifications",
                      "user",
                      "needs",
                      "building"
                    ],
                    "modelAnswer": "Verification asks 'Are we building the product right?' (against specs), while validation asks 'Are we building the right product?' (meeting user needs).",
                    "explanation": "Both reviews and execution tests contribute to V&V.",
                    "difficulty": "easy",
                    "tags": [
                      "cs-301",
                      "shortAnswer"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-sa2",
                    "prompt": "Why does the testing pyramid recommend more unit tests than end-to-end UI tests?",
                    "keywords": [
                      "fast",
                      "faster",
                      "cheap",
                      "flaky",
                      "isolate",
                      "feedback"
                    ],
                    "modelAnswer": "Unit tests are much faster, less flaky, cheaper to maintain, and pinpoint exact failing functions immediately.",
                    "explanation": "End-to-end tests remain valuable in smaller numbers for critical user journeys.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "shortAnswer"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-sa3",
                    "prompt": "Why is 100% statement coverage insufficient to guarantee correctness?",
                    "keywords": [
                      "branch",
                      "edge",
                      "missing",
                      "logic",
                      "path",
                      "condition"
                    ],
                    "modelAnswer": "Statement coverage can execute every line once while still missing false branches, edge inputs, or omitted requirements.",
                    "explanation": "Branch and boundary testing provide stronger coverage.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "shortAnswer"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-sa4",
                    "prompt": "How does Boundary Value Analysis catch common programming bugs?",
                    "keywords": [
                      "edge",
                      "limit",
                      "off-by-one",
                      "min",
                      "max",
                      "boundary"
                    ],
                    "modelAnswer": "Developers frequently miswrite < vs <= at range boundaries, so testing values right at and adjacent to limits catches off-by-one errors.",
                    "explanation": "Boundary tests complement equivalence partitioning.",
                    "difficulty": "hard",
                    "tags": [
                      "cs-301",
                      "shortAnswer"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-sa5",
                    "prompt": "What is the role of Continuous Integration (CI) in software quality?",
                    "keywords": [
                      "automate",
                      "build",
                      "test",
                      "merge",
                      "early",
                      "catch"
                    ],
                    "modelAnswer": "CI automatically builds and runs tests on every code change so integration bugs are caught before merging.",
                    "explanation": "Automated checks keep the main branch releasable.",
                    "difficulty": "medium",
                    "tags": [
                      "cs-301",
                      "shortAnswer"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "cs301-c2-sa6",
                    "prompt": "Explain the purpose of Continuous Integration (CI) pipelines in maintaining software quality.",
                    "keywords": [
                      "automate",
                      "build",
                      "test",
                      "commit"
                    ],
                    "modelAnswer": "CI automatically builds the codebase and runs automated unit/integration tests on every commit, catching integration defects and regressions early.",
                    "difficulty": "medium",
                    "tags": [
                      "ci",
                      "qa"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Think about automated builds and rapid feedback on commits.",
                    "explanation": "Frequent automated verification prevents long integration freezes and isolates breaking commits immediately.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ]
              }
            }
          ]
        }
      ]
    },
    {
      "id": "dept-bus",
      "name": "Business Administration",
      "description": "Management strategy, leadership, financial reporting, and cost accounting.",
      "icon": "briefcase",
      "courses": [
        {
          "id": "bus-201",
          "code": "BUS-201",
          "category": "Management",
          "name": "Principles of Management",
          "description": "Planning, organizing, leading, controlling, and strategic operations.",
          "chapters": [
            {
              "id": "bus201-ch1",
              "title": "Chapter 1: Management Functions & Strategy",
              "description": "POLC framework, SWOT analysis, and competitive advantage.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "bus201-c1-mc1",
                    "prompt": "Which four functions form the classic management framework?",
                    "options": [
                      "Planning, Organizing, Leading, Controlling",
                      "Coding, Testing, Deploying, Billing",
                      "Hiring, Firing, Auditing, Investing",
                      "Selling, Advertising, Shipping, Returning"
                    ],
                    "answerIndex": 0,
                    "explanation": "The POLC framework summarizes core managerial responsibilities: Planning, Organizing, Leading, and Controlling.",
                    "difficulty": "easy",
                    "tags": [
                      "bus-201",
                      "multipleChoice"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-mc2",
                    "prompt": "In a SWOT analysis, which two factors represent internal organizational characteristics?",
                    "options": [
                      "Opportunities and Threats",
                      "Strengths and Weaknesses",
                      "Strengths and Opportunities",
                      "Weaknesses and Threats"
                    ],
                    "answerIndex": 1,
                    "explanation": "Strengths and Weaknesses are internal to the organization; Opportunities and Threats are external.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "multipleChoice"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-mc3",
                    "prompt": "Setting measurable goals and deciding the actions needed to achieve them belongs to:",
                    "options": [
                      "Controlling",
                      "Planning",
                      "Staffing",
                      "Auditing"
                    ],
                    "answerIndex": 1,
                    "explanation": "Planning defines objectives and maps out strategies and resources to reach them.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "multipleChoice"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-mc4",
                    "prompt": "Comparing actual performance against planned targets and correcting deviations is:",
                    "options": [
                      "Controlling",
                      "Brainstorming",
                      "Forecasting",
                      "Delegating"
                    ],
                    "answerIndex": 0,
                    "explanation": "The controlling function monitors metrics and triggers corrective action when results diverge.",
                    "difficulty": "hard",
                    "tags": [
                      "bus-201",
                      "multipleChoice"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-mc5",
                    "prompt": "Which managerial level focuses primarily on long-term corporate strategy and mission?",
                    "options": [
                      "First-line supervisors",
                      "Top-level executives",
                      "Interns",
                      "Shift clerks"
                    ],
                    "answerIndex": 1,
                    "explanation": "Top management sets organization-wide vision, strategy, and multi-year direction.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "multipleChoice"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-mc6",
                    "prompt": "In Michael Porter's Five Forces framework, which factor directly raises the threat of new entrants?",
                    "options": [
                      "High capital requirements",
                      "Low economies of scale and minimal switching costs",
                      "Strong patent protection",
                      "Strict government licensing"
                    ],
                    "answerIndex": 1,
                    "difficulty": "hard",
                    "tags": [
                      "strategy",
                      "porter"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Low barriers make it easy for newcomers to enter.",
                    "explanation": "Low scale economies and low customer switching costs reduce entry barriers, inviting competitors.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "trueFalse": [
                  {
                    "id": "bus201-c1-tf1",
                    "prompt": "Efficiency means doing things right (minimizing wasted resources), while effectiveness means doing the right things (achieving goals).",
                    "answer": true,
                    "explanation": "Managers balance resource efficiency with goal effectiveness.",
                    "difficulty": "easy",
                    "tags": [
                      "bus-201",
                      "trueFalse"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-tf2",
                    "prompt": "In SWOT analysis, rising competitor prices and market growth are classified as internal Weaknesses.",
                    "answer": false,
                    "explanation": "External market trends and competitors belong to Opportunities and Threats.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "trueFalse"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-tf3",
                    "prompt": "Delegation transfers task authority while the manager retains ultimate accountability.",
                    "answer": true,
                    "explanation": "Managers empower subordinates with authority but remain accountable for overall outcomes.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "trueFalse"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-tf4",
                    "prompt": "SMART goals should be vague so employees can interpret them differently.",
                    "answer": false,
                    "explanation": "SMART stands for Specific, Measurable, Achievable, Relevant, and Time-bound.",
                    "difficulty": "hard",
                    "tags": [
                      "bus-201",
                      "trueFalse"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-tf5",
                    "prompt": "A mission statement explains why an organization exists and whom it serves.",
                    "answer": true,
                    "explanation": "Mission defines current purpose, whereas vision paints the desired future state.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "trueFalse"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-tf6",
                    "prompt": "Operational planning focuses on broad 5-to-10 year organization-wide positioning set solely by the board of directors.",
                    "answer": false,
                    "difficulty": "easy",
                    "tags": [
                      "planning",
                      "strategy"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Distinguish long-term strategic plans from short-term operational plans.",
                    "explanation": "Long-term positioning is strategic planning; operational planning covers short-term day-to-day execution.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "matching": [
                  {
                    "id": "bus201-c1-mat1",
                    "prompt": "Match each management function with its core activity.",
                    "pairs": [
                      {
                        "left": "Planning",
                        "right": "Define goals and strategies"
                      },
                      {
                        "left": "Organizing",
                        "right": "Assign tasks and structure teams"
                      },
                      {
                        "left": "Leading",
                        "right": "Motivate and guide people"
                      },
                      {
                        "left": "Controlling",
                        "right": "Monitor KPIs and correct course"
                      }
                    ],
                    "explanation": "Each POLC function supports coordinated execution.",
                    "difficulty": "easy",
                    "tags": [
                      "bus-201",
                      "matching"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-mat2",
                    "prompt": "Match each SWOT component with an example.",
                    "pairs": [
                      {
                        "left": "Strength",
                        "right": "Strong engineering brand reputation"
                      },
                      {
                        "left": "Weakness",
                        "right": "Outdated internal IT systems"
                      },
                      {
                        "left": "Opportunity",
                        "right": "Growing demand in new region"
                      },
                      {
                        "left": "Threat",
                        "right": "New low-cost competitor entering"
                      }
                    ],
                    "explanation": "SWOT separates internal capabilities from external market forces.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "matching"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-mat3",
                    "prompt": "Match each Mintzberg managerial skill category to its focus.",
                    "pairs": [
                      {
                        "left": "Technical Skills",
                        "right": "Job-specific domain expertise"
                      },
                      {
                        "left": "Human Skills",
                        "right": "Communication and teamwork"
                      },
                      {
                        "left": "Conceptual Skills",
                        "right": "Big-picture strategic thinking"
                      },
                      {
                        "left": "Decision Skills",
                        "right": "Evaluating trade-offs under uncertainty"
                      }
                    ],
                    "explanation": "Conceptual skills grow in importance at senior levels; technical skills dominate first-line roles.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "matching"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-mat4",
                    "prompt": "Match each Porter competitive strategy to its approach.",
                    "pairs": [
                      {
                        "left": "Cost Leadership",
                        "right": "Lowest operational cost in industry"
                      },
                      {
                        "left": "Differentiation",
                        "right": "Unique value customers pay more for"
                      },
                      {
                        "left": "Focus Strategy",
                        "right": "Serving a specialized niche segment"
                      },
                      {
                        "left": "Benchmarking",
                        "right": "Comparing processes against top peers"
                      }
                    ],
                    "explanation": "Firms gain advantage by leading on cost, differentiation, or niche focus.",
                    "difficulty": "hard",
                    "tags": [
                      "bus-201",
                      "matching"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-mat5",
                    "prompt": "Match each planning horizon to its typical timeframe.",
                    "pairs": [
                      {
                        "left": "Strategic Plan",
                        "right": "3–5+ years company-wide direction"
                      },
                      {
                        "left": "Tactical Plan",
                        "right": "1–2 years departmental execution"
                      },
                      {
                        "left": "Operational Plan",
                        "right": "Weekly or monthly routine schedules"
                      },
                      {
                        "left": "Contingency Plan",
                        "right": "Backup response for disruptions"
                      }
                    ],
                    "explanation": "Plans cascade from long-term strategy down to daily operations.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "matching"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-mat6",
                    "prompt": "Match each generic Porter competitive strategy to its business logic.",
                    "pairs": [
                      {
                        "left": "Cost Leadership",
                        "right": "Achieve lowest industry production cost at scale"
                      },
                      {
                        "left": "Differentiation",
                        "right": "Offer unique features justifying a price premium"
                      },
                      {
                        "left": "Cost Focus",
                        "right": "Serve a narrow market niche with lowest cost"
                      },
                      {
                        "left": "Differentiation Focus",
                        "right": "Tailor specialized premium value to a specific niche"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "strategy",
                      "porter"
                    ],
                    "examSource": "Final Exam 2024",
                    "hint": "Combine competitive scope (broad vs. niche) with advantage (cost vs. uniqueness).",
                    "explanation": "Porter's generic strategies cross broad/narrow scope with low cost or differentiation.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "fillBlank": [
                  {
                    "id": "bus201-c1-fb1",
                    "prompt": "In the SMART goal acronym, the 'M' stands for ________.",
                    "accepted": [
                      "measurable"
                    ],
                    "explanation": "Measurable goals define concrete metrics to track progress.",
                    "difficulty": "easy",
                    "tags": [
                      "bus-201",
                      "fillBlank"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-fb2",
                    "prompt": "The number of subordinates reporting directly to a single manager is called the ________ of control.",
                    "accepted": [
                      "span"
                    ],
                    "explanation": "Span of control shapes organizational hierarchy width.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "fillBlank"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-fb3",
                    "prompt": "In SWOT analysis, external favorable trends are called ________.",
                    "accepted": [
                      "opportunities"
                    ],
                    "explanation": "Opportunities are external conditions a firm can leverage.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "fillBlank"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-fb4",
                    "prompt": "A clear visual metric used to track progress toward strategic objectives is abbreviated as ________.",
                    "accepted": [
                      "KPI",
                      "key performance indicator"
                    ],
                    "explanation": "KPIs quantify how effectively objectives are being met.",
                    "difficulty": "hard",
                    "tags": [
                      "bus-201",
                      "fillBlank"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-fb5",
                    "prompt": "Achieving organizational goals with minimal wasted time or money combines effectiveness and ________.",
                    "accepted": [
                      "efficiency"
                    ],
                    "explanation": "Efficiency measures input-to-output resource optimization.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "fillBlank"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-fb6",
                    "prompt": "External factors outside an organization's direct control in SWOT are Opportunities and ___.",
                    "accepted": [
                      "threats"
                    ],
                    "difficulty": "easy",
                    "tags": [
                      "swot",
                      "strategy"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "S and W are internal; O and T are external.",
                    "explanation": "Opportunities and Threats assess favorable and unfavorable external market forces.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "bus201-c1-sa1",
                    "prompt": "Contrast effectiveness and efficiency in management.",
                    "keywords": [
                      "goals",
                      "right",
                      "resources",
                      "waste",
                      "output",
                      "minimize"
                    ],
                    "modelAnswer": "Effectiveness means achieving the right organizational goals, whereas efficiency means accomplishing them with minimal wasted resources.",
                    "explanation": "A firm should be both effective (right target) and efficient (low waste).",
                    "difficulty": "easy",
                    "tags": [
                      "bus-201",
                      "shortAnswer"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-sa2",
                    "prompt": "Why do organizations conduct a SWOT analysis before setting strategy?",
                    "keywords": [
                      "internal",
                      "external",
                      "strengths",
                      "weaknesses",
                      "opportunities",
                      "threats"
                    ],
                    "modelAnswer": "SWOT aligns internal strengths and weaknesses with external opportunities and threats so leaders choose realistic, competitive strategies.",
                    "explanation": "It links self-assessment with environmental scanning.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "shortAnswer"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-sa3",
                    "prompt": "Explain why conceptual skills become more critical as a manager is promoted.",
                    "keywords": [
                      "big picture",
                      "strategy",
                      "complex",
                      "organization",
                      "long-term",
                      "departments"
                    ],
                    "modelAnswer": "Senior leaders coordinate multiple departments and long-term strategy, requiring big-picture systems thinking rather than only hands-on technical tasks.",
                    "explanation": "Technical skills remain helpful, but holistic judgment dominates executive roles.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "shortAnswer"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-sa4",
                    "prompt": "What happens if planning occurs without the controlling function?",
                    "keywords": [
                      "track",
                      "measure",
                      "deviation",
                      "correct",
                      "feedback",
                      "goals"
                    ],
                    "modelAnswer": "Without controlling, managers cannot detect deviations from targets or make timely corrections to stay on track.",
                    "explanation": "Planning and controlling form a closed feedback loop.",
                    "difficulty": "hard",
                    "tags": [
                      "bus-201",
                      "shortAnswer"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-sa5",
                    "prompt": "Give one benefit of clear delegation in a growing team.",
                    "keywords": [
                      "empower",
                      "develop",
                      "workload",
                      "focus",
                      "skills",
                      "faster"
                    ],
                    "modelAnswer": "Delegation frees managers for higher-priority strategy while developing employees' skills and speeding up execution.",
                    "explanation": "Effective delegation builds organizational capacity.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "shortAnswer"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c1-sa6",
                    "prompt": "How do SMART goals improve managerial controlling compared to vague objectives?",
                    "keywords": [
                      "measurable",
                      "time",
                      "specific",
                      "standard"
                    ],
                    "modelAnswer": "SMART goals provide Specific, Measurable, Achievable, Relevant, and Time-bound benchmarks, giving managers objective performance standards to track and correct deviations.",
                    "difficulty": "medium",
                    "tags": [
                      "goals",
                      "controlling"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Link measurability and deadlines to performance evaluation.",
                    "explanation": "Concrete metrics and deadlines allow objective comparison between actual and planned results.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ]
              }
            },
            {
              "id": "bus201-ch2",
              "title": "Chapter 2: Operations & Organizational Behavior",
              "description": "Lean operations, motivation theories, and team leadership.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "bus201-c2-mc1",
                    "prompt": "Which operations approach minimizes inventory holding costs by receiving materials only when needed?",
                    "options": [
                      "Just-in-Time (JIT)",
                      "Mass Stockpiling",
                      "Blind Buffering",
                      "Seasonal Hoarding"
                    ],
                    "answerIndex": 0,
                    "explanation": "Just-in-Time synchronizes supplier deliveries with production demand to cut inventory waste.",
                    "difficulty": "easy",
                    "tags": [
                      "bus-201",
                      "multipleChoice"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-mc2",
                    "prompt": "In Maslow's hierarchy of needs, which level sits at the top?",
                    "options": [
                      "Safety needs",
                      "Physiological needs",
                      "Self-actualization",
                      "Social belonging"
                    ],
                    "answerIndex": 2,
                    "explanation": "Self-actualization represents realizing one's full creative and personal potential.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "multipleChoice"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-mc3",
                    "prompt": "A process step whose limited capacity constrains the throughput of the entire workflow is called a:",
                    "options": [
                      "Catalyst",
                      "Bottleneck",
                      "Dividend",
                      "Matrix"
                    ],
                    "answerIndex": 1,
                    "explanation": "Total system output cannot exceed the throughput of its bottleneck step.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "multipleChoice"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-mc4",
                    "prompt": "Which leadership style involves team members in decision-making before finalizing a choice?",
                    "options": [
                      "Autocratic",
                      "Democratic / Participative",
                      "Laissez-faire neglect",
                      "Coercive"
                    ],
                    "answerIndex": 1,
                    "explanation": "Democratic leaders solicit input from team members, boosting buy-in and idea quality.",
                    "difficulty": "hard",
                    "tags": [
                      "bus-201",
                      "multipleChoice"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-mc5",
                    "prompt": "Six Sigma quality methodology primarily aims to:",
                    "options": [
                      "Increase product defects",
                      "Reduce process variation and defects",
                      "Eliminate customer surveys",
                      "Double inventory size"
                    ],
                    "answerIndex": 1,
                    "explanation": "Six Sigma uses statistical tools (DMAIC) to reduce variation and defects.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "multipleChoice"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-mc6",
                    "prompt": "Which metric equals total output divided by total inputs (e.g., labor + capital + materials)?",
                    "options": [
                      "Liquidity Ratio",
                      "Total Factor Productivity",
                      "Span of Control",
                      "Current Asset Turnover"
                    ],
                    "answerIndex": 1,
                    "difficulty": "medium",
                    "tags": [
                      "operations",
                      "productivity"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Combines multiple input categories in the denominator.",
                    "explanation": "Multifactor (total factor) productivity divides output by combined labor, capital, and material inputs.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "trueFalse": [
                  {
                    "id": "bus201-c2-tf1",
                    "prompt": "In Herzberg's Two-Factor Theory, adequate salary and safe working conditions are 'hygiene factors' that prevent dissatisfaction.",
                    "answer": true,
                    "explanation": "Hygiene factors prevent dissatisfaction, while motivators (achievement, recognition) drive active engagement.",
                    "difficulty": "easy",
                    "tags": [
                      "bus-201",
                      "trueFalse"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-tf2",
                    "prompt": "Adding extra workers to a non-bottleneck step automatically increases overall factory output.",
                    "answer": false,
                    "explanation": "Improving a non-bottleneck simply creates extra waiting inventory before the bottleneck.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "trueFalse"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-tf3",
                    "prompt": "Continuous improvement (Kaizen) emphasizes small, ongoing process refinements by all staff.",
                    "answer": true,
                    "explanation": "Kaizen encourages regular incremental enhancements across every team.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "trueFalse"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-tf4",
                    "prompt": "Intrinsic motivation comes solely from external cash bonuses and threats of punishment.",
                    "answer": false,
                    "explanation": "Intrinsic motivation stems from internal interest, mastery, autonomy, and purpose.",
                    "difficulty": "hard",
                    "tags": [
                      "bus-201",
                      "trueFalse"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-tf5",
                    "prompt": "Cross-functional teams bring together specialists from different departments to solve shared problems.",
                    "answer": true,
                    "explanation": "Combining engineering, marketing, and finance reduces handoff delays.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "trueFalse"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-tf6",
                    "prompt": "A narrow span of control means each manager directly supervises a very large number of frontline employees.",
                    "answer": false,
                    "difficulty": "easy",
                    "tags": [
                      "structure",
                      "organization"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Narrow = few direct reports per manager, producing taller hierarchies.",
                    "explanation": "A narrow span assigns few subordinates per supervisor, creating taller organizational layers.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "matching": [
                  {
                    "id": "bus201-c2-mat1",
                    "prompt": "Match each Tuckman team development stage to its behavior.",
                    "pairs": [
                      {
                        "left": "Forming",
                        "right": "Members get acquainted and clarify goals"
                      },
                      {
                        "left": "Storming",
                        "right": "Roles and differing opinions spark conflict"
                      },
                      {
                        "left": "Norming",
                        "right": "Shared rules and trust emerge"
                      },
                      {
                        "left": "Performing",
                        "right": "High autonomy and cohesive delivery"
                      }
                    ],
                    "explanation": "Teams typically progress through Forming, Storming, Norming, and Performing.",
                    "difficulty": "easy",
                    "tags": [
                      "bus-201",
                      "matching"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-mat2",
                    "prompt": "Match each lean waste or quality concept to its meaning.",
                    "pairs": [
                      {
                        "left": "Just-in-Time",
                        "right": "Produce/receive only as needed"
                      },
                      {
                        "left": "Kaizen",
                        "right": "Ongoing incremental improvement"
                      },
                      {
                        "left": "Bottleneck",
                        "right": "Capacity-limiting step in a process"
                      },
                      {
                        "left": "Quality Assurance",
                        "right": "Preventing defects via process design"
                      }
                    ],
                    "explanation": "Lean operations remove non-value-adding waste while safeguarding quality.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "matching"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-mat3",
                    "prompt": "Match each leadership style to when it fits best.",
                    "pairs": [
                      {
                        "left": "Autocratic",
                        "right": "Urgent crisis requiring instant command"
                      },
                      {
                        "left": "Democratic",
                        "right": "Complex problem needing team expertise"
                      },
                      {
                        "left": "Transformational",
                        "right": "Inspiring major cultural/strategic change"
                      },
                      {
                        "left": "Servant",
                        "right": "Empowering and unblocking team members"
                      }
                    ],
                    "explanation": "Effective leaders adapt style to context, urgency, and team maturity.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "matching"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-mat4",
                    "prompt": "Match each motivation theory to its core idea.",
                    "pairs": [
                      {
                        "left": "Maslow",
                        "right": "Five-tier hierarchy from survival to growth"
                      },
                      {
                        "left": "Herzberg",
                        "right": "Hygiene factors vs motivators"
                      },
                      {
                        "left": "McGregor Theory Y",
                        "right": "Employees are self-motivated and responsible"
                      },
                      {
                        "left": "Expectancy Theory",
                        "right": "Effort depends on expected reward value"
                      }
                    ],
                    "explanation": "Motivation models explain what energizes and sustains employee effort.",
                    "difficulty": "hard",
                    "tags": [
                      "bus-201",
                      "matching"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-mat5",
                    "prompt": "Match each DMAIC phase in Six Sigma to its goal.",
                    "pairs": [
                      {
                        "left": "Define",
                        "right": "Clarify problem and customer requirements"
                      },
                      {
                        "left": "Measure",
                        "right": "Collect baseline process data"
                      },
                      {
                        "left": "Analyze",
                        "right": "Identify root causes of defects"
                      },
                      {
                        "left": "Control",
                        "right": "Sustain gains with monitoring"
                      }
                    ],
                    "explanation": "DMAIC (Define, Measure, Analyze, Improve, Control) structures data-driven quality improvement.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "matching"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-mat6",
                    "prompt": "Match each quality management approach to its central idea.",
                    "pairs": [
                      {
                        "left": "Kaizen",
                        "right": "Continuous incremental workplace improvement"
                      },
                      {
                        "left": "Six Sigma",
                        "right": "Data-driven defect reduction (â‰¤ 3.4 per million)"
                      },
                      {
                        "left": "Kanban",
                        "right": "Visual pull cards limiting work-in-progress"
                      },
                      {
                        "left": "Poka-Yoke",
                        "right": "Mistake-proofing processes against human error"
                      }
                    ],
                    "difficulty": "hard",
                    "tags": [
                      "lean",
                      "quality"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Kaizen = continuous small steps; Six Sigma = statistical defect threshold.",
                    "explanation": "Lean and TQM tools work together to reduce variation, waste, and human error.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "fillBlank": [
                  {
                    "id": "bus201-c2-fb1",
                    "prompt": "The lean inventory approach abbreviated as JIT stands for ________.",
                    "accepted": [
                      "just-in-time",
                      "just in time"
                    ],
                    "explanation": "Just-in-Time reduces warehouse holding costs and exposes process issues.",
                    "difficulty": "easy",
                    "tags": [
                      "bus-201",
                      "fillBlank"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-fb2",
                    "prompt": "The Japanese management philosophy of continuous small improvements is called ________.",
                    "accepted": [
                      "kaizen"
                    ],
                    "explanation": "Kaizen literally means 'change for the better'.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "fillBlank"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-fb3",
                    "prompt": "In operations, the single slowest step restricting total output is the ________.",
                    "accepted": [
                      "bottleneck"
                    ],
                    "explanation": "Throughput improvements must target the bottleneck first.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "fillBlank"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-fb4",
                    "prompt": "In Tuckman's model, the stage where team disagreements over roles surface is ________.",
                    "accepted": [
                      "storming"
                    ],
                    "explanation": "Constructive conflict during Storming precedes healthy Norming.",
                    "difficulty": "hard",
                    "tags": [
                      "bus-201",
                      "fillBlank"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-fb5",
                    "prompt": "Motivation driven by internal enjoyment and personal purpose is called ________ motivation.",
                    "accepted": [
                      "intrinsic"
                    ],
                    "explanation": "Intrinsic motivation persists without constant external rewards.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "fillBlank"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-fb6",
                    "prompt": "If 240 units are produced using 60 labor hours, labor productivity equals ___ units per labor hour.",
                    "accepted": [
                      "4",
                      "4.0"
                    ],
                    "tolerance": 0.05,
                    "difficulty": "easy",
                    "tags": [
                      "operations",
                      "productivity"
                    ],
                    "examSource": "Quiz 2025",
                    "hint": "Divide 240 by 60.",
                    "explanation": "Labor productivity = 240 units / 60 hours = 4.0 units/hour.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "bus201-c2-sa1",
                    "prompt": "Why must process improvement efforts focus first on the bottleneck?",
                    "keywords": [
                      "throughput",
                      "capacity",
                      "limit",
                      "output",
                      "slowest",
                      "inventory"
                    ],
                    "modelAnswer": "Because the bottleneck caps overall system throughput; speeding up other steps only builds idle work-in-process inventory.",
                    "explanation": "Theory of Constraints prioritizes elevating the limiting constraint.",
                    "difficulty": "easy",
                    "tags": [
                      "bus-201",
                      "shortAnswer"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-sa2",
                    "prompt": "Distinguish between hygiene factors and motivators in Herzberg's theory.",
                    "keywords": [
                      "dissatisfaction",
                      "satisfy",
                      "pay",
                      "conditions",
                      "recognition",
                      "growth"
                    ],
                    "modelAnswer": "Hygiene factors (pay, safety, policy) prevent dissatisfaction when adequate, while motivators (achievement, recognition, growth) actively inspire higher performance.",
                    "explanation": "Fixing hygiene alone removes complaints without creating engagement.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "shortAnswer"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-sa3",
                    "prompt": "State one risk of relying purely on a Just-in-Time (JIT) supply chain.",
                    "keywords": [
                      "disruption",
                      "delay",
                      "shortage",
                      "buffer",
                      "supplier",
                      "halt"
                    ],
                    "modelAnswer": "With minimal safety stock, any supplier delay or transit disruption can quickly halt production.",
                    "explanation": "Firms balance lean costs against supply-chain resilience.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "shortAnswer"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-sa4",
                    "prompt": "When is participative/democratic leadership better than autocratic leadership?",
                    "keywords": [
                      "complex",
                      "buy-in",
                      "expertise",
                      "ideas",
                      "creative",
                      "team"
                    ],
                    "modelAnswer": "When decisions benefit from diverse team expertise and require strong employee buy-in rather than split-second emergency orders.",
                    "explanation": "Involvement improves solution quality and commitment.",
                    "difficulty": "hard",
                    "tags": [
                      "bus-201",
                      "shortAnswer"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-sa5",
                    "prompt": "How does Total Quality Management (TQM) view responsibility for quality?",
                    "keywords": [
                      "everyone",
                      "all",
                      "every",
                      "organization",
                      "customer",
                      "continuous"
                    ],
                    "modelAnswer": "TQM treats quality as everyone's responsibility across the organization rather than only the final inspection department.",
                    "explanation": "Building quality in early costs less than inspecting defects out later.",
                    "difficulty": "medium",
                    "tags": [
                      "bus-201",
                      "shortAnswer"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c2-sa6",
                    "prompt": "Describe one major advantage and one challenge of a matrix organizational structure.",
                    "keywords": [
                      "functional",
                      "project",
                      "dual",
                      "conflict"
                    ],
                    "modelAnswer": "A matrix structure shares specialized functional talent flexibly across projects, but dual reporting lines (functional and project managers) can trigger role conflict and power struggles.",
                    "difficulty": "hard",
                    "tags": [
                      "structure",
                      "org-behavior"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Think about two bosses and cross-functional resource sharing.",
                    "explanation": "Matrices balance specialization with project agility at the expense of unity of command.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ]
              }
            },
            {
              "id": "bus201-ch3",
              "title": "Chapter 3: Leadership, Motivation & Change Management",
              "description": "Motivation theories, leadership styles, team dynamics, and Kotter change steps.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "bus201-c3-mc1",
                    "prompt": "In Herzberg's Two-Factor Theory, which factor acts primarily as a 'motivator' driving job satisfaction rather than merely preventing dissatisfaction?",
                    "options": [
                      "Base salary",
                      "Company policy",
                      "Meaningful recognition and achievement",
                      "Physical office lighting"
                    ],
                    "answerIndex": 2,
                    "difficulty": "medium",
                    "tags": [
                      "motivation",
                      "herzberg"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Separate intrinsic motivators from extrinsic hygiene factors.",
                    "explanation": "Achievement, recognition, and growth serve as intrinsic motivators, while pay and policies are hygiene factors.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-mc2",
                    "prompt": "Which leadership style inspires followers to transcend self-interest through shared vision and intellectual stimulation?",
                    "options": [
                      "Laissez-faire",
                      "Transformational",
                      "Autocratic",
                      "Bureaucratic"
                    ],
                    "answerIndex": 1,
                    "difficulty": "easy",
                    "tags": [
                      "leadership",
                      "transformational"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Contrast transactional exchanges with vision-driven inspiration.",
                    "explanation": "Transformational leaders align values, inspire innovation, and elevate employee commitment.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-mc3",
                    "prompt": "According to Tuckman's five-stage group model, which stage features open conflict over roles before norms stabilize?",
                    "options": [
                      "Forming",
                      "Storming",
                      "Performing",
                      "Adjourning"
                    ],
                    "answerIndex": 1,
                    "difficulty": "easy",
                    "tags": [
                      "teams",
                      "tuckman"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Forming â†’ S_____ â†’ Norming â†’ Performing â†’ Adjourning.",
                    "explanation": "The storming stage surfaces disagreements over leadership, priorities, and team roles.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-mc4",
                    "prompt": "In Expectancy Theory (Vroom), Motivation = Expectancy Ã— Instrumentality Ã— ___.",
                    "options": [
                      "Valence",
                      "Equity",
                      "Autonomy",
                      "Tenure"
                    ],
                    "answerIndex": 0,
                    "difficulty": "hard",
                    "tags": [
                      "motivation",
                      "vroom"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "V_____ measures how much the employee values the promised reward.",
                    "explanation": "If any of Expectancy, Instrumentality, or Valence is zero, overall motivational force drops to zero.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-mc5",
                    "prompt": "What is the very first step in Kotter's 8-step change management model?",
                    "options": [
                      "Generate short-term wins",
                      "Create a sense of urgency",
                      "Anchor new approaches in culture",
                      "Empower broad-based action"
                    ],
                    "answerIndex": 1,
                    "difficulty": "medium",
                    "tags": [
                      "change-management",
                      "kotter"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Teams rarely mobilize until everyone recognizes why staying put is risky.",
                    "explanation": "Kotter begins by establishing urgency so stakeholders back the need for transformation.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-mc6",
                    "prompt": "Which component of Maslow's hierarchy sits at the top once physiological, safety, social, and esteem needs are satisfied?",
                    "options": [
                      "Security",
                      "Belongingness",
                      "Self-actualization",
                      "Compensation"
                    ],
                    "answerIndex": 2,
                    "difficulty": "easy",
                    "tags": [
                      "motivation",
                      "maslow"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Realizing one's fullest creative and personal potential.",
                    "explanation": "Self-actualization represents reaching personal growth and highest capability.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "trueFalse": [
                  {
                    "id": "bus201-c3-tf1",
                    "prompt": "In Douglas McGregor's Theory Y, managers assume employees inherently dislike work and must be coerced.",
                    "answer": false,
                    "difficulty": "easy",
                    "tags": [
                      "motivation",
                      "mcgregor"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Theory X assumes aversion to work; Theory Y assumes self-direction.",
                    "explanation": "Theory X views workers as work-averse; Theory Y assumes people are self-motivated when committed.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-tf2",
                    "prompt": "Lewin's three-stage change model follows the sequence Unfreeze â†’ Change â†’ Refreeze.",
                    "answer": true,
                    "difficulty": "easy",
                    "tags": [
                      "change-management",
                      "lewin"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Prepare for change, execute it, then stabilize the new state.",
                    "explanation": "Lewin's model prepares norms (unfreeze), moves behavior (change), and reinforces new habits (refreeze).",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-tf3",
                    "prompt": "High employee psychological safety makes team members more willing to report errors and propose novel ideas.",
                    "answer": true,
                    "difficulty": "medium",
                    "tags": [
                      "teams",
                      "culture"
                    ],
                    "examSource": "Quiz 2025",
                    "hint": "Psychological safety reduces fear of interpersonal embarrassment.",
                    "explanation": "Teams with high psychological safety catch problems earlier and learn faster from mistakes.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-tf4",
                    "prompt": "Transactional leadership relies primarily on contingent rewards and corrective monitoring rather than emotional inspiration.",
                    "answer": true,
                    "difficulty": "medium",
                    "tags": [
                      "leadership"
                    ],
                    "examSource": "Final Exam 2024",
                    "hint": "Think clear goals plus pay/bonus exchange for meeting targets.",
                    "explanation": "Transactional leaders motivate via structured exchanges, KPIs, and management by exception.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-tf5",
                    "prompt": "Under Adams' Equity Theory, employees compare their outcome-to-input ratio solely against their own past salary without noticing peers.",
                    "answer": false,
                    "difficulty": "medium",
                    "tags": [
                      "motivation",
                      "equity"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Equity focuses on perceived fairness relative to referent others.",
                    "explanation": "Equity theory centers on comparing one's rewards/effort ratio against relevant peers.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-tf6",
                    "prompt": "Celebrating early short-term wins during a multi-year transformation helps overcome skepticism and build momentum.",
                    "answer": true,
                    "difficulty": "easy",
                    "tags": [
                      "change-management",
                      "kotter"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Kotter Step 6 specifically highlights visible early milestones.",
                    "explanation": "Visible short-term wins validate the change effort and sustain organizational buy-in.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "matching": [
                  {
                    "id": "bus201-c3-mat1",
                    "prompt": "Match each motivation theorist to their central framework.",
                    "pairs": [
                      {
                        "left": "Abraham Maslow",
                        "right": "Five-tier Hierarchy of Needs"
                      },
                      {
                        "left": "Frederick Herzberg",
                        "right": "Hygiene vs. Motivator Two-Factor Model"
                      },
                      {
                        "left": "Victor Vroom",
                        "right": "Expectancy Ã— Instrumentality Ã— Valence"
                      },
                      {
                        "left": "J. Stacy Adams",
                        "right": "Perceived Outcome/Input Equity Theory"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "motivation"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Associate Maslow with tiers and Adams with fairness ratios.",
                    "explanation": "Content theories (Maslow, Herzberg) explain what drives needs; process theories (Vroom, Adams) explain cognitive choice.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-mat2",
                    "prompt": "Match each Tuckman team stage to its typical team behavior.",
                    "pairs": [
                      {
                        "left": "Forming",
                        "right": "Polite orientation and ambiguity about roles"
                      },
                      {
                        "left": "Storming",
                        "right": "Interpersonal friction over authority and goals"
                      },
                      {
                        "left": "Norming",
                        "right": "Shared standards and rising team cohesion"
                      },
                      {
                        "left": "Performing",
                        "right": "High autonomous synergy toward objectives"
                      }
                    ],
                    "difficulty": "easy",
                    "tags": [
                      "teams",
                      "tuckman"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Conflict peaks in Storming; cohesion sets in during Norming.",
                    "explanation": "Teams progress through orientation, conflict resolution, shared norms, and peak execution.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-mat3",
                    "prompt": "Match each leadership style to when it works best.",
                    "pairs": [
                      {
                        "left": "Autocratic",
                        "right": "Urgent crisis requiring rapid command"
                      },
                      {
                        "left": "Democratic / Participative",
                        "right": "Complex design needing expert team buy-in"
                      },
                      {
                        "left": "Transformational",
                        "right": "Major turnaround or culture renewal"
                      },
                      {
                        "left": "Servant Leadership",
                        "right": "Removing blockers to help specialists thrive"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "leadership"
                    ],
                    "examSource": "Quiz 2025",
                    "hint": "Crises require fast top-down action; innovation benefits from participation.",
                    "explanation": "Effective leaders adapt their style to task urgency, team maturity, and organizational context.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-mat4",
                    "prompt": "Match each source of French & Raven organizational power to its origin.",
                    "pairs": [
                      {
                        "left": "Legitimate Power",
                        "right": "Formal position or title in hierarchy"
                      },
                      {
                        "left": "Expert Power",
                        "right": "Specialized skill or rare knowledge"
                      },
                      {
                        "left": "Referent Power",
                        "right": "Admiration, trust, and personal charisma"
                      },
                      {
                        "left": "Reward Power",
                        "right": "Authority to grant bonuses or promotions"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "leadership",
                      "power"
                    ],
                    "examSource": "Final Exam 2024",
                    "hint": "Personal power (Expert, Referent) follows the individual rather than title.",
                    "explanation": "Organizational influence blends positional authority with personal credibility and expertise.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-mat5",
                    "prompt": "Match each change resistance cause to the appropriate managerial response.",
                    "pairs": [
                      {
                        "left": "Lack of information",
                        "right": "Transparent communication and Q&A forums"
                      },
                      {
                        "left": "Fear of skill obsolescence",
                        "right": "Targeted upskilling and coaching"
                      },
                      {
                        "left": "Loss of control",
                        "right": "Involving affected staff in rollout design"
                      },
                      {
                        "left": "Short-term disruption fatigue",
                        "right": "Phased milestones and workload pacing"
                      }
                    ],
                    "difficulty": "hard",
                    "tags": [
                      "change-management"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Diagnose the root fear before picking education, training, or participation.",
                    "explanation": "Matching interventions to root causes lowers friction more effectively than top-down mandates.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-mat6",
                    "prompt": "Match each Hackman & Oldham core job characteristic to its psychological effect.",
                    "pairs": [
                      {
                        "left": "Skill Variety",
                        "right": "Uses diverse talents in meaningful work"
                      },
                      {
                        "left": "Autonomy",
                        "right": "Increases personal responsibility for outcomes"
                      },
                      {
                        "left": "Task Significance",
                        "right": "Shows visible impact on customers or society"
                      },
                      {
                        "left": "Feedback",
                        "right": "Provides direct clarity on actual performance"
                      }
                    ],
                    "difficulty": "hard",
                    "tags": [
                      "motivation",
                      "job-design"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Autonomy creates ownership; feedback closes the learning loop.",
                    "explanation": "The Job Characteristics Model enriches roles to boost intrinsic motivation and satisfaction.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "fillBlank": [
                  {
                    "id": "bus201-c3-fb1",
                    "prompt": "In Kurt Lewin's three-stage change model, preparing the organization to let go of old habits is called ___.",
                    "accepted": [
                      "unfreezing",
                      "unfreeze"
                    ],
                    "difficulty": "easy",
                    "tags": [
                      "change-management",
                      "lewin"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "The first stage before Change and Refreeze.",
                    "explanation": "Unfreezing reduces inertia and shows why current routines must evolve.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-fb2",
                    "prompt": "In Vroom's Expectancy Theory, the value an employee places on a reward is called ___.",
                    "accepted": [
                      "valence"
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "motivation",
                      "vroom"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Expectancy Ã— Instrumentality Ã— ___.",
                    "explanation": "Valence reflects how attractive or undesirable an anticipated outcome feels to the person.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-fb3",
                    "prompt": "Empowering employees with decision-making discretion over how they execute tasks increases job ___.",
                    "accepted": [
                      "autonomy"
                    ],
                    "difficulty": "easy",
                    "tags": [
                      "motivation",
                      "job-design"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Self-governance in work scheduling and methods.",
                    "explanation": "Autonomy gives workers ownership over process choices and results.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-fb4",
                    "prompt": "In Herzberg's theory, pay and working conditions that prevent dissatisfaction without strongly motivating are called ___ factors.",
                    "accepted": [
                      "hygiene"
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "motivation",
                      "herzberg"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Opposite of intrinsic 'motivator' factors.",
                    "explanation": "Hygiene factors must be adequate to prevent complaints, while motivators generate enthusiasm.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-fb5",
                    "prompt": "Power derived from an individual's specialized knowledge and technical skill is called ___ power.",
                    "accepted": [
                      "expert"
                    ],
                    "difficulty": "easy",
                    "tags": [
                      "leadership",
                      "power"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "One of French & Raven's personal power bases.",
                    "explanation": "Expert power comes from competence peers depend on and trust.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-fb6",
                    "prompt": "In Expectancy Theory, if Expectancy = 0.8, Instrumentality = 0.5, and Valence = 10, Motivational Force equals ___.",
                    "accepted": [
                      "4",
                      "4.0"
                    ],
                    "tolerance": 0.05,
                    "difficulty": "hard",
                    "tags": [
                      "motivation",
                      "vroom"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Multiply 0.8 Ã— 0.5 Ã— 10.",
                    "explanation": "M = 0.8 Ã— 0.5 Ã— 10 = 4.0.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "bus201-c3-sa1",
                    "prompt": "Explain why communicating a clear 'why' and inviting participation reduces employee resistance to organizational change.",
                    "keywords": [
                      "trust",
                      "control",
                      "uncertainty",
                      "buy-in"
                    ],
                    "modelAnswer": "Clear rationale reduces uncertainty and builds trust, while involving employees in shaping the transition restores a sense of control and strengthens genuine buy-in.",
                    "difficulty": "medium",
                    "tags": [
                      "change-management"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Address both uncertainty reduction and psychological ownership.",
                    "explanation": "People rarely resist change itself as strongly as sudden surprises imposed without voice.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-sa2",
                    "prompt": "Distinguish between Intrinsic and Extrinsic motivation with one concrete workplace example of each.",
                    "keywords": [
                      "intrinsic",
                      "extrinsic",
                      "reward",
                      "satisfaction"
                    ],
                    "modelAnswer": "Intrinsic motivation stems from internal enjoyment or mastery of the task itself (e.g., solving a complex engineering challenge), whereas extrinsic motivation relies on external rewards (e.g., a quarterly bonus or promotion).",
                    "difficulty": "easy",
                    "tags": [
                      "motivation"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Contrast internal fulfillment with external incentives.",
                    "explanation": "Balancing fair extrinsic rewards with intrinsically engaging work sustains long-term effort.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-sa3",
                    "prompt": "How do SMART feedback cycles and goal-setting theory (Locke & Latham) lift team performance?",
                    "keywords": [
                      "specific",
                      "challenging",
                      "feedback",
                      "effort"
                    ],
                    "modelAnswer": "Specific, challenging goals focus attention and raise effort compared to 'do your best' instructions, while timely feedback lets employees adjust strategies toward targets.",
                    "difficulty": "medium",
                    "tags": [
                      "motivation",
                      "goals"
                    ],
                    "examSource": "Final Exam 2024",
                    "hint": "Mention goal specificity, difficulty, and feedback loops.",
                    "explanation": "Clear stretch targets paired with feedback outperform vague encouragement.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-sa4",
                    "prompt": "Compare Transformational Leadership with Transactional Leadership in stable versus rapidly shifting markets.",
                    "keywords": [
                      "vision",
                      "exchange",
                      "reward",
                      "change"
                    ],
                    "modelAnswer": "Transactional leadership excels in stable operations via clear KPIs and contingent rewards, whereas transformational leadership drives rapid change by rallying teams around a compelling vision.",
                    "difficulty": "hard",
                    "tags": [
                      "leadership"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Link stability/execution with exchanges, and disruption with vision.",
                    "explanation": "Great executives pair transformational vision with disciplined transactional execution.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-sa5",
                    "prompt": "Why is 'Refreezing' necessary at the end of Lewin's organizational change model?",
                    "keywords": [
                      "culture",
                      "habits",
                      "revert",
                      "reinforce"
                    ],
                    "modelAnswer": "Without updating incentives, policies, and cultural norms to reinforce the new way of working, teams naturally revert back to legacy habits once leadership attention shifts.",
                    "difficulty": "medium",
                    "tags": [
                      "change-management",
                      "lewin"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Think about what prevents backsliding after a launch.",
                    "explanation": "Institutionalizing new metrics and rewards locks behavioral gains in place.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "bus201-c3-sa6",
                    "prompt": "Explain one practical strategy a manager can use to prevent social loafing inside project teams.",
                    "keywords": [
                      "individual",
                      "accountability",
                      "visibility",
                      "size"
                    ],
                    "modelAnswer": "Keep teams small and assign distinct, individually visible deliverables so each member's contribution is measurable and personally accountable.",
                    "difficulty": "medium",
                    "tags": [
                      "teams",
                      "org-behavior"
                    ],
                    "examSource": "Quiz 2025",
                    "hint": "Make individual contributions identifiable and meaningful.",
                    "explanation": "Social loafing declines sharply when personal effort and outcomes remain visible.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ]
              }
            }
          ]
        },
        {
          "id": "acc-204",
          "code": "ACC-204",
          "category": "Finance & Accounting",
          "name": "Financial & Managerial Accounting",
          "description": "Accounting equation, accrual reporting, cost behavior, and break-even analysis.",
          "chapters": [
            {
              "id": "acc204-ch1",
              "title": "Chapter 1: Financial Statements & Double-Entry",
              "description": "Balance sheet equation, debits/credits, and accrual accounting.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "acc204-c1-mc1",
                    "prompt": "Which formula represents the fundamental accounting equation on a Balance Sheet?",
                    "options": [
                      "Assets = Liabilities + Equity",
                      "Revenue = Assets - Liabilities",
                      "Equity = Assets + Liabilities",
                      "Profit = Cash + Debt"
                    ],
                    "answerIndex": 0,
                    "explanation": "Resources owned (Assets) are financed by creditors (Liabilities) or owners (Equity).",
                    "difficulty": "easy",
                    "tags": [
                      "acc-204",
                      "multipleChoice"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-mc2",
                    "prompt": "Which financial statement reports revenues and expenses over a period of time?",
                    "options": [
                      "Balance Sheet",
                      "Income Statement",
                      "Trial Ledger",
                      "Depreciation Schedule"
                    ],
                    "answerIndex": 1,
                    "explanation": "The Income Statement measures profitability (Net Income = Revenues - Expenses) across a reporting period.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "multipleChoice"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-mc3",
                    "prompt": "Under double-entry bookkeeping, increasing an Asset account is recorded as a:",
                    "options": [
                      "Debit",
                      "Credit",
                      "Write-off",
                      "Accrual"
                    ],
                    "answerIndex": 0,
                    "explanation": "Asset accounts carry normal debit balances, so debits increase assets.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "multipleChoice"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-mc4",
                    "prompt": "Which ratio measures a company's short-term liquidity using Current Assets / Current Liabilities?",
                    "options": [
                      "Debt-to-Equity Ratio",
                      "Current Ratio",
                      "Return on Equity",
                      "Gross Margin"
                    ],
                    "answerIndex": 1,
                    "explanation": "The Current Ratio assesses whether short-term assets cover obligations due within one year.",
                    "difficulty": "hard",
                    "tags": [
                      "acc-204",
                      "multipleChoice"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-mc5",
                    "prompt": "Cash received from customers before goods are delivered is recorded initially as:",
                    "options": [
                      "Unearned Revenue (Liability)",
                      "Operating Expense",
                      "Common Stock",
                      "Goodwill"
                    ],
                    "answerIndex": 0,
                    "explanation": "The company owes goods or services, creating an Unearned Revenue liability until earned.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "multipleChoice"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-mc6",
                    "prompt": "If Total Assets are $420,000 and Total Liabilities are $165,000, what is Owner's Equity?",
                    "options": [
                      "$585,000",
                      "$255,000",
                      "$165,000",
                      "$265,000"
                    ],
                    "answerIndex": 1,
                    "difficulty": "easy",
                    "tags": [
                      "accounting-equation",
                      "balance-sheet"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Apply Equity = Assets âˆ’ Liabilities.",
                    "explanation": "Assets ($420,000) âˆ’ Liabilities ($165,000) = $255,000 Equity.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "trueFalse": [
                  {
                    "id": "acc204-c1-tf1",
                    "prompt": "Under accrual accounting, revenue is recognized when earned even if cash has not yet been collected.",
                    "answer": true,
                    "explanation": "Accrual accounting matches economic activity to the period earned rather than cash timing.",
                    "difficulty": "easy",
                    "tags": [
                      "acc-204",
                      "trueFalse"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-tf2",
                    "prompt": "A Balance Sheet reports financial performance across an entire fiscal year.",
                    "answer": false,
                    "explanation": "A Balance Sheet is a snapshot at a specific point in time; the Income Statement covers a period.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "trueFalse"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-tf3",
                    "prompt": "In every valid journal entry, total debits must equal total credits.",
                    "answer": true,
                    "explanation": "Balancing debits and credits preserves the accounting equation.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "trueFalse"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-tf4",
                    "prompt": "Depreciation of equipment is a direct cash outflow each month.",
                    "answer": false,
                    "explanation": "Depreciation allocates historical asset cost over its useful life and is a non-cash expense.",
                    "difficulty": "hard",
                    "tags": [
                      "acc-204",
                      "trueFalse"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-tf5",
                    "prompt": "Net income increases Retained Earnings when dividends are zero.",
                    "answer": true,
                    "explanation": "Undistributed profits flow into Owner's/Stockholders' Equity via Retained Earnings.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "trueFalse"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-tf6",
                    "prompt": "Prepaid insurance initially recorded on the balance sheet is classified as a current asset until consumed over time.",
                    "answer": true,
                    "difficulty": "medium",
                    "tags": [
                      "adjusting-entries",
                      "assets"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Future economic benefit paid in advance sits as an asset before expensing.",
                    "explanation": "Prepaid expenses represent future benefits and are adjusted to expense as periods pass.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "matching": [
                  {
                    "id": "acc204-c1-mat1",
                    "prompt": "Match each financial statement with what it shows.",
                    "pairs": [
                      {
                        "left": "Balance Sheet",
                        "right": "Assets, liabilities, and equity at a date"
                      },
                      {
                        "left": "Income Statement",
                        "right": "Revenues, expenses, and net profit over period"
                      },
                      {
                        "left": "Cash Flow Statement",
                        "right": "Operating, investing, and financing cash"
                      },
                      {
                        "left": "Retained Earnings",
                        "right": "Cumulative profit kept in the business"
                      }
                    ],
                    "explanation": "Together these statements summarize financial position, profitability, and cash movement.",
                    "difficulty": "easy",
                    "tags": [
                      "acc-204",
                      "matching"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-mat2",
                    "prompt": "Match each account type with its normal balance.",
                    "pairs": [
                      {
                        "left": "Cash (Asset)",
                        "right": "Debit balance"
                      },
                      {
                        "left": "Accounts Payable (Liability)",
                        "right": "Credit balance"
                      },
                      {
                        "left": "Sales Revenue",
                        "right": "Credit balance"
                      },
                      {
                        "left": "Rent Expense",
                        "right": "Debit balance"
                      }
                    ],
                    "explanation": "Assets and expenses increase with debits; liabilities, equity, and revenues increase with credits.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "matching"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-mat3",
                    "prompt": "Match each balance sheet item to its category.",
                    "pairs": [
                      {
                        "left": "Accounts Receivable",
                        "right": "Current Asset"
                      },
                      {
                        "left": "Delivery Truck",
                        "right": "Long-term Fixed Asset"
                      },
                      {
                        "left": "Bank Loan (5-year)",
                        "right": "Non-current Liability"
                      },
                      {
                        "left": "Common Stock",
                        "right": "Shareholders' Equity"
                      }
                    ],
                    "explanation": "Classification reflects liquidity horizon and ownership vs creditor claims.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "matching"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-mat4",
                    "prompt": "Match each accounting principle to its meaning.",
                    "pairs": [
                      {
                        "left": "Matching Principle",
                        "right": "Record expenses in same period as related revenue"
                      },
                      {
                        "left": "Historical Cost",
                        "right": "Record assets at original purchase price"
                      },
                      {
                        "left": "Going Concern",
                        "right": "Assume business continues operating"
                      },
                      {
                        "left": "Materiality",
                        "right": "Focus on items large enough to influence decisions"
                      }
                    ],
                    "explanation": "Core accounting principles ensure consistent, comparable reporting.",
                    "difficulty": "hard",
                    "tags": [
                      "acc-204",
                      "matching"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-mat5",
                    "prompt": "Match each cash flow section with an example transaction.",
                    "pairs": [
                      {
                        "left": "Operating Cash Flow",
                        "right": "Cash collected from daily sales"
                      },
                      {
                        "left": "Investing Cash Flow",
                        "right": "Purchasing factory machinery"
                      },
                      {
                        "left": "Financing Cash Flow",
                        "right": "Issuing shares or repaying debt"
                      },
                      {
                        "left": "Non-Cash Expense",
                        "right": "Annual depreciation charge"
                      }
                    ],
                    "explanation": "Separating cash flow sources helps investors assess core operational cash generation.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "matching"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-mat6",
                    "prompt": "Match each financial statement item to its normal account balance side.",
                    "pairs": [
                      {
                        "left": "Accounts Receivable",
                        "right": "Debit"
                      },
                      {
                        "left": "Accounts Payable",
                        "right": "Credit"
                      },
                      {
                        "left": "Service Revenue",
                        "right": "Credit"
                      },
                      {
                        "left": "Salaries Expense",
                        "right": "Debit"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "debits-credits",
                      "double-entry"
                    ],
                    "examSource": "Quiz 2025",
                    "hint": "Assets and Expenses carry normal Debit balances.",
                    "explanation": "Assets/Expenses increase with Debits; Liabilities/Revenues/Equity increase with Credits.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "fillBlank": [
                  {
                    "id": "acc204-c1-fb1",
                    "prompt": "In double-entry accounting, total debits must always equal total ________.",
                    "accepted": [
                      "credits",
                      "credit"
                    ],
                    "explanation": "Every transaction has equal debit and credit totals.",
                    "difficulty": "easy",
                    "tags": [
                      "acc-204",
                      "fillBlank"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-fb2",
                    "prompt": "The accounting equation states: Assets = Liabilities + ________.",
                    "accepted": [
                      "equity",
                      "owner's equity",
                      "owners equity",
                      "stockholders' equity"
                    ],
                    "explanation": "Equity represents the residual claim on assets after liabilities.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "fillBlank"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-fb3",
                    "prompt": "Amounts owed to suppliers for goods bought on credit are recorded as Accounts ________.",
                    "accepted": [
                      "payable"
                    ],
                    "explanation": "Accounts Payable is a current liability.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "fillBlank"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-fb4",
                    "prompt": "Gross Profit equals Sales Revenue minus Cost of Goods ________.",
                    "accepted": [
                      "sold"
                    ],
                    "explanation": "COGS (Cost of Goods Sold) captures direct production or purchase costs of sold units.",
                    "difficulty": "hard",
                    "tags": [
                      "acc-204",
                      "fillBlank"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-fb5",
                    "prompt": "The systematic allocation of a tangible asset's cost over its useful life is called ________.",
                    "accepted": [
                      "depreciation"
                    ],
                    "explanation": "Depreciation matches long-lived asset cost to the periods that benefit from it.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "fillBlank"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-fb6",
                    "prompt": "A company earns $85,000 in revenue and incurs $52,500 in expenses. Net income equals $___.",
                    "accepted": [
                      "32500",
                      "32,500",
                      "32500.00"
                    ],
                    "tolerance": 1,
                    "difficulty": "easy",
                    "tags": [
                      "income-statement",
                      "net-income"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Subtract total expenses from total revenues.",
                    "explanation": "Net Income = $85,000 âˆ’ $52,500 = $32,500.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "acc204-c1-sa1",
                    "prompt": "Why does accrual accounting give a clearer picture of profitability than cash-basis accounting?",
                    "keywords": [
                      "earned",
                      "incurred",
                      "period",
                      "match",
                      "matching",
                      "timing"
                    ],
                    "modelAnswer": "Accrual accounting recognizes revenues when earned and expenses when incurred, matching performance to the correct period regardless of cash timing.",
                    "explanation": "Cash timing can distort short-term profitability when credit sales or prepayments occur.",
                    "difficulty": "easy",
                    "tags": [
                      "acc-204",
                      "shortAnswer"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-sa2",
                    "prompt": "Explain why Profitable firms can still run out of cash.",
                    "keywords": [
                      "receivable",
                      "inventory",
                      "loan",
                      "equipment",
                      "cash flow",
                      "credit"
                    ],
                    "modelAnswer": "Profit includes non-cash credit sales (Accounts Receivable) while cash may be tied up in inventory, equipment purchases, or debt repayments.",
                    "explanation": "Cash flow management is distinct from accrual net income.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "shortAnswer"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-sa3",
                    "prompt": "What does a Current Ratio below 1.0 signal to analysts?",
                    "keywords": [
                      "current",
                      "liabilities",
                      "assets",
                      "liquidity",
                      "short-term",
                      "pay"
                    ],
                    "modelAnswer": "It indicates current liabilities exceed current assets, signaling potential difficulty paying short-term obligations on time.",
                    "explanation": "Lenders watch liquidity ratios closely.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "shortAnswer"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-sa4",
                    "prompt": "Why is Unearned Revenue classified as a liability instead of revenue?",
                    "keywords": [
                      "obligation",
                      "owe",
                      "deliver",
                      "earned",
                      "service",
                      "future"
                    ],
                    "modelAnswer": "Because the company has collected cash upfront and still owes goods or services in the future; it becomes revenue only when earned.",
                    "explanation": "It settles once the obligation is fulfilled.",
                    "difficulty": "hard",
                    "tags": [
                      "acc-204",
                      "shortAnswer"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-sa5",
                    "prompt": "What is the purpose of a Trial Balance before preparing financial statements?",
                    "keywords": [
                      "debits",
                      "credits",
                      "equal",
                      "balance",
                      "error",
                      "verify"
                    ],
                    "modelAnswer": "A trial balance verifies that total debits equal total credits across all ledger accounts and helps spot posting errors.",
                    "explanation": "It is an internal check prior to adjustments and statements.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "shortAnswer"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c1-sa6",
                    "prompt": "Why are closing entries recorded at the end of an accounting period, and which accounts do they reset?",
                    "keywords": [
                      "temporary",
                      "revenue",
                      "expense",
                      "retained"
                    ],
                    "modelAnswer": "Closing entries reset temporary accounts (revenues, expenses, and dividends) to zero at period-end by transferring their net effect into permanent Retained Earnings.",
                    "difficulty": "hard",
                    "tags": [
                      "closing-entries",
                      "cycle"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Distinguish temporary income-statement accounts from permanent balance-sheet accounts.",
                    "explanation": "Resetting temporary accounts ensures next period's income statement measures only the new period.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ]
              }
            },
            {
              "id": "acc204-ch2",
              "title": "Chapter 2: Cost Behavior & Break-Even Analysis",
              "description": "Fixed vs variable costs, contribution margin, and CVP budgeting.",
              "questions": {
                "multipleChoice": [
                  {
                    "id": "acc204-c2-mc1",
                    "prompt": "How is Contribution Margin per unit calculated?",
                    "options": [
                      "Selling price per unit - Variable cost per unit",
                      "Total revenue - Fixed costs",
                      "Fixed costs / Total units",
                      "Variable cost + Fixed cost"
                    ],
                    "answerIndex": 0,
                    "explanation": "Each unit's contribution margin pays toward fixed costs and then generates operating profit.",
                    "difficulty": "easy",
                    "tags": [
                      "acc-204",
                      "multipleChoice"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-mc2",
                    "prompt": "Which cost remains constant in total within the relevant range regardless of production volume?",
                    "options": [
                      "Direct materials",
                      "Fixed cost (e.g., factory rent)",
                      "Sales commission",
                      "Packaging per unit"
                    ],
                    "answerIndex": 1,
                    "explanation": "Total fixed costs stay flat across normal capacity, so fixed cost per unit falls as volume rises.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "multipleChoice"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-mc3",
                    "prompt": "At the break-even point, operating profit equals:",
                    "options": [
                      "Zero",
                      "Total fixed costs",
                      "Total revenue",
                      "Contribution margin"
                    ],
                    "answerIndex": 0,
                    "explanation": "Break-even occurs when Total Revenue equals Total Costs (fixed + variable), leaving zero profit.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "multipleChoice"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-mc4",
                    "prompt": "Break-even sales volume in units equals:",
                    "options": [
                      "Fixed Costs / Contribution Margin per unit",
                      "Variable Costs / Selling Price",
                      "Total Sales / Fixed Costs",
                      "Profit * Variable Cost"
                    ],
                    "answerIndex": 0,
                    "explanation": "Dividing total fixed costs by each unit's contribution margin gives the exact unit count needed to cover fixed costs.",
                    "difficulty": "hard",
                    "tags": [
                      "acc-204",
                      "multipleChoice"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-mc5",
                    "prompt": "A cost that has already been incurred and cannot be recovered or changed by any future decision is a:",
                    "options": [
                      "Opportunity cost",
                      "Sunk cost",
                      "Variable cost",
                      "Marginal cost"
                    ],
                    "answerIndex": 1,
                    "explanation": "Sunk costs are irrelevant to future incremental decision-making.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "multipleChoice"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-mc6",
                    "prompt": "A product sells for $50 with $30 variable cost per unit and $40,000 fixed costs. What is the break-even volume in units?",
                    "options": [
                      "800 units",
                      "1,333 units",
                      "2,000 units",
                      "2,500 units"
                    ],
                    "answerIndex": 2,
                    "difficulty": "medium",
                    "tags": [
                      "cvp",
                      "break-even"
                    ],
                    "examSource": "Midterm 2025",
                    "hint": "Unit contribution margin = $50 âˆ’ $30 = $20.",
                    "explanation": "Break-even units = Fixed Costs ($40,000) / CM per unit ($20) = 2,000 units.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "trueFalse": [
                  {
                    "id": "acc204-c2-tf1",
                    "prompt": "As production volume increases within the relevant range, total variable cost increases proportionally.",
                    "answer": true,
                    "explanation": "Variable costs scale with units produced, while unit variable cost remains constant.",
                    "difficulty": "easy",
                    "tags": [
                      "acc-204",
                      "trueFalse"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-tf2",
                    "prompt": "Sunk costs should heavily influence whether a company continues a failing project.",
                    "answer": false,
                    "explanation": "Decisions should evaluate future incremental revenues and costs, ignoring unrecoverable sunk costs.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "trueFalse"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-tf3",
                    "prompt": "Margin of Safety measures how far actual or budgeted sales exceed the break-even point.",
                    "answer": true,
                    "explanation": "A higher margin of safety indicates lower risk of slipping into a loss if demand dips.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "trueFalse"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-tf4",
                    "prompt": "Direct materials and direct labor are generally categorized as prime costs.",
                    "answer": true,
                    "explanation": "Prime Cost = Direct Materials + Direct Labor.",
                    "difficulty": "hard",
                    "tags": [
                      "acc-204",
                      "trueFalse"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-tf5",
                    "prompt": "An unfavorable cost variance means actual spending was lower than budgeted spending.",
                    "answer": false,
                    "explanation": "An unfavorable cost variance occurs when actual cost exceeds the standard/budgeted cost.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "trueFalse"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-tf6",
                    "prompt": "Fixed costs per unit decrease as production volume increases within the relevant range.",
                    "answer": true,
                    "difficulty": "medium",
                    "tags": [
                      "cost-behavior",
                      "fixed-costs"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Constant total fixed cost is spread across more units.",
                    "explanation": "While total fixed cost stays constant, dividing by larger output reduces fixed cost per unit.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "matching": [
                  {
                    "id": "acc204-c2-mat1",
                    "prompt": "Match each cost classification to an example.",
                    "pairs": [
                      {
                        "left": "Fixed Cost",
                        "right": "Monthly warehouse lease"
                      },
                      {
                        "left": "Variable Cost",
                        "right": "Raw material per unit produced"
                      },
                      {
                        "left": "Mixed Cost",
                        "right": "Base utility fee plus per-kWh charge"
                      },
                      {
                        "left": "Opportunity Cost",
                        "right": "Foregone benefit of next best alternative"
                      }
                    ],
                    "explanation": "Managerial accounting classifies costs by behavior and decision relevance.",
                    "difficulty": "easy",
                    "tags": [
                      "acc-204",
                      "matching"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-mat2",
                    "prompt": "Match each CVP metric to its formula or meaning.",
                    "pairs": [
                      {
                        "left": "Contribution Margin",
                        "right": "Sales minus variable costs"
                      },
                      {
                        "left": "Break-Even Units",
                        "right": "Fixed costs / unit contribution margin"
                      },
                      {
                        "left": "Margin of Safety",
                        "right": "Actual sales minus break-even sales"
                      },
                      {
                        "left": "Operating Leverage",
                        "right": "Proportion of fixed vs variable costs"
                      }
                    ],
                    "explanation": "Cost-Volume-Profit metrics help managers forecast profit sensitivity to volume changes.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "matching"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-mat3",
                    "prompt": "Match each budgeting term to its purpose.",
                    "pairs": [
                      {
                        "left": "Master Budget",
                        "right": "Comprehensive annual financial plan"
                      },
                      {
                        "left": "Flexible Budget",
                        "right": "Adjusts budgeted costs for actual volume"
                      },
                      {
                        "left": "Variance Analysis",
                        "right": "Explains gap between actual and budget"
                      },
                      {
                        "left": "Cash Budget",
                        "right": "Forecasts monthly cash inflows and outflows"
                      }
                    ],
                    "explanation": "Flexible budgets enable fair performance comparison when sales volume differs from plan.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "matching"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-mat4",
                    "prompt": "Match each manufacturing cost group to its components.",
                    "pairs": [
                      {
                        "left": "Prime Cost",
                        "right": "Direct materials + Direct labor"
                      },
                      {
                        "left": "Conversion Cost",
                        "right": "Direct labor + Manufacturing overhead"
                      },
                      {
                        "left": "Product Cost",
                        "right": "Inventoried until units are sold"
                      },
                      {
                        "left": "Period Cost",
                        "right": "Expensed immediately (e.g., admin salaries)"
                      }
                    ],
                    "explanation": "Product costs attach to inventory; period costs hit the income statement immediately.",
                    "difficulty": "hard",
                    "tags": [
                      "acc-204",
                      "matching"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-mat5",
                    "prompt": "Match each relevant-costing decision rule to its focus.",
                    "pairs": [
                      {
                        "left": "Make vs Buy",
                        "right": "Compare avoidable internal cost vs supplier price"
                      },
                      {
                        "left": "Special Order",
                        "right": "Accept if price exceeds incremental cost"
                      },
                      {
                        "left": "Sunk Cost",
                        "right": "Past spending ignored in future choices"
                      },
                      {
                        "left": "Constrained Resource",
                        "right": "Maximize contribution per bottleneck hour"
                      }
                    ],
                    "explanation": "Relevant costing focuses solely on future cash flows that differ between alternatives.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "matching"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-mat6",
                    "prompt": "Match each managerial cost term to its decision-making definition.",
                    "pairs": [
                      {
                        "left": "Sunk Cost",
                        "right": "Past expenditure irrelevant to future decisions"
                      },
                      {
                        "left": "Opportunity Cost",
                        "right": "Benefit forgone by choosing an alternative"
                      },
                      {
                        "left": "Direct Material",
                        "right": "Raw input easily traced to finished product"
                      },
                      {
                        "left": "Contribution Margin Ratio",
                        "right": "(Sales âˆ’ Variable Costs) Ã· Sales"
                      }
                    ],
                    "difficulty": "medium",
                    "tags": [
                      "cost-concepts",
                      "cvp"
                    ],
                    "examSource": "Final Exam 2024",
                    "hint": "Sunk costs are ignored; opportunity costs represent forgone benefits.",
                    "explanation": "Relevant costing excludes sunk costs and incorporates opportunity costs and contribution margins.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "fillBlank": [
                  {
                    "id": "acc204-c2-fb1",
                    "prompt": "The point where total revenue equals total cost and profit is zero is the ________ point.",
                    "accepted": [
                      "break-even",
                      "breakeven",
                      "break even"
                    ],
                    "explanation": "At break-even, total contribution margin exactly equals total fixed costs.",
                    "difficulty": "easy",
                    "tags": [
                      "acc-204",
                      "fillBlank"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-fb2",
                    "prompt": "Sales revenue minus total variable costs equals total ________ margin.",
                    "accepted": [
                      "contribution"
                    ],
                    "explanation": "Contribution margin funds fixed expenses and profit.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "fillBlank"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-fb3",
                    "prompt": "An unrecoverable past expense that should not sway future choices is a ________ cost.",
                    "accepted": [
                      "sunk"
                    ],
                    "explanation": "Sunk costs cannot be altered by current or future actions.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "fillBlank"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-fb4",
                    "prompt": "A budget that recalculates expected costs based on actual achieved activity volume is a ________ budget.",
                    "accepted": [
                      "flexible"
                    ],
                    "explanation": "Flexible budgets isolate efficiency variances from volume variances.",
                    "difficulty": "hard",
                    "tags": [
                      "acc-204",
                      "fillBlank"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-fb5",
                    "prompt": "Direct labor plus manufacturing overhead equals total ________ cost.",
                    "accepted": [
                      "conversion"
                    ],
                    "explanation": "Conversion costs transform raw materials into finished goods.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "fillBlank"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-fb6",
                    "prompt": "If budgeted sales are $100,000 and break-even sales are $72,000, the margin of safety percentage is ___%.",
                    "accepted": [
                      "28",
                      "28.0"
                    ],
                    "tolerance": 0.1,
                    "difficulty": "medium",
                    "tags": [
                      "margin-of-safety",
                      "cvp"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Compute (100,000 âˆ’ 72,000) / 100,000 Ã— 100.",
                    "explanation": "Margin of Safety = ($100,000 âˆ’ $72,000) / $100,000 = 28%.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  }
                ],
                "shortAnswer": [
                  {
                    "id": "acc204-c2-sa1",
                    "prompt": "Why should sunk costs be excluded from future business decisions?",
                    "keywords": [
                      "past",
                      "unrecoverable",
                      "change",
                      "future",
                      "irrelevant",
                      "differ"
                    ],
                    "modelAnswer": "Sunk costs occurred in the past and cannot be recovered or changed regardless of which alternative is chosen, making them irrelevant to future outcomes.",
                    "explanation": "Good decisions compare only future incremental costs and benefits.",
                    "difficulty": "easy",
                    "tags": [
                      "acc-204",
                      "shortAnswer"
                    ],
                    "examSource": "Core Syllabus",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-sa2",
                    "prompt": "Explain how fixed cost per unit changes as production volume increases.",
                    "keywords": [
                      "decrease",
                      "decreases",
                      "falls",
                      "spread",
                      "lower",
                      "more units"
                    ],
                    "modelAnswer": "Fixed cost per unit decreases as production rises because the same total fixed cost is spread across more units.",
                    "explanation": "This economies-of-scale effect boosts profit margins above break-even.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "shortAnswer"
                    ],
                    "examSource": "Midterm 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-sa3",
                    "prompt": "What is the value of a flexible budget compared to a static budget?",
                    "keywords": [
                      "actual",
                      "volume",
                      "fair",
                      "compare",
                      "adjust",
                      "activity"
                    ],
                    "modelAnswer": "A flexible budget adjusts expected costs for actual activity volume, allowing fair evaluation of cost control even when sales differ from initial forecasts.",
                    "explanation": "Comparing actual variable costs at 12,000 units against a static 10,000-unit budget would be misleading.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "shortAnswer"
                    ],
                    "examSource": "Quiz 2024",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-sa4",
                    "prompt": "How does a company with high operating leverage behave when sales fluctuate?",
                    "keywords": [
                      "fixed",
                      "sensitive",
                      "profit",
                      "swing",
                      "rise",
                      "drop"
                    ],
                    "modelAnswer": "Because fixed costs are high relative to variable costs, small changes in sales produce large percentage swings in profit (both up and down).",
                    "explanation": "Higher fixed costs raise break-even volume but magnify gains beyond it.",
                    "difficulty": "hard",
                    "tags": [
                      "acc-204",
                      "shortAnswer"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-sa5",
                    "prompt": "When facing a scarce machine-hour bottleneck, how should a firm prioritize products?",
                    "keywords": [
                      "contribution",
                      "margin",
                      "hour",
                      "constraint",
                      "bottleneck",
                      "highest"
                    ],
                    "modelAnswer": "Prioritize products with the highest contribution margin per constrained bottleneck hour rather than highest margin per unit.",
                    "explanation": "Maximizing return per scarce resource unit yields maximum total profit.",
                    "difficulty": "medium",
                    "tags": [
                      "acc-204",
                      "shortAnswer"
                    ],
                    "examSource": "Lab Assessment",
                    "hint": "Focus on the core definition and eliminate options that contradict the principle.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
                  },
                  {
                    "id": "acc204-c2-sa6",
                    "prompt": "Explain why mixed (semi-variable) costs must be separated into fixed and variable components before CVP analysis.",
                    "keywords": [
                      "fixed",
                      "variable",
                      "predict",
                      "volume"
                    ],
                    "modelAnswer": "CVP modeling assumes costs are purely fixed or purely variable with volume; splitting mixed costs allows managers to forecast total cost and contribution margin accurately across output levels.",
                    "difficulty": "hard",
                    "tags": [
                      "mixed-costs",
                      "cvp"
                    ],
                    "examSource": "Final Exam 2025",
                    "hint": "CVP formulas rely on knowing unit variable cost and constant fixed cost.",
                    "explanation": "Separating mixed costs (e.g., via high-low or regression) prevents distorted break-even projections.",
                    "updatedAt": "2026-12-21T00:00:00.000Z"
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
