import Foundation

// MARK: - All game content (5 stages, fully written)

enum GameContent {
    static let stages: [Stage] = [stage1, stage2, stage3, stage4, stage5]

    // MARK: Stage 1 — What Are First Principles?
    static let stage1 = Stage(
        id: "stage1",
        number: 1,
        title: "What Are First Principles?",
        subtitle: "Think from scratch, not from tradition",
        description: "Learn the foundation of one of the most powerful thinking tools ever discovered — and understand why the best minds in history swear by it.",
        icon: "brain",
        colorHex: "8B5CF6",
        lessons: [s1_lesson1, s1_lesson2, s1_lesson3],
        xpReward: 50,
        requiredStageIds: []
    )

    static let s1_lesson1 = Lesson(
        id: "s1_l1",
        title: "The Idea That Changed Everything",
        type: .text(pages: [
            LessonPage(id: "s1_l1_p1", heading: "What Is First-Principles Thinking?",
                body: "First-principles thinking means breaking a problem down to its most fundamental truths — the things you know for certain are true — and then building your reasoning up from there.\n\nInstead of copying what others do or reasoning by analogy (\"this is how it's always been done\"), you start from zero and reconstruct reality from the ground up.",
                icon: "brain", highlight: "Start from what you know is true. Build up from there."),
            LessonPage(id: "s1_l1_p2", heading: "The Analogy Trap",
                body: "Most people reason by analogy: \"X works like Y, so let's do what Y does.\" This is fast and often useful, but it locks you inside existing assumptions.\n\nExample: For decades, people assumed batteries would always be expensive because \"they always have been.\" No one questioned the fundamental cost of the materials.",
                icon: "link", highlight: "Analogy thinking inherits all the mistakes of the past."),
            LessonPage(id: "s1_l1_p3", heading: "Elon Musk's Battery Insight",
                body: "When Musk considered building electric cars, experts said battery packs cost $600/kWh and always would. He asked: what are batteries actually made of?\n\nCobalt, nickel, aluminum, carbon, polymer — materials you can buy on commodity markets for ~$80/kWh. The rest was assembly cost and profit margin. This insight made Tesla possible.",
                icon: "bolt.car", highlight: "Question the price, not just the price tag."),
            LessonPage(id: "s1_l1_p4", heading: "Aristotle's Definition",
                body: "Aristotle called first principles \"the first basis from which a thing is known.\" He believed all knowledge ultimately rests on a small set of foundational truths.\n\nModern versions: Richard Feynman's \"first you must not fool yourself,\" and Descartes' systematic doubt — questioning everything until you reach what cannot be doubted.",
                icon: "scroll", highlight: "Philosophy and physics both agree: start with bedrock."),
        ]),
        xpReward: 20,
        estimatedMinutes: 4
    )

    static let s1_lesson2 = Lesson(
        id: "s1_l2",
        title: "Spot the Difference",
        type: .quiz(questions: [
            QuizQuestion(id: "s1_q1", question: "A startup founder says: \"All successful apps have a social feed, so ours must too.\" This is an example of:",
                options: ["First-principles thinking", "Analogy-based thinking", "Deductive reasoning", "Socratic method"],
                correctIndex: 1,
                explanation: "Copying what successful apps do is reasoning by analogy — inheriting assumptions without questioning whether they're fundamental."),
            QuizQuestion(id: "s1_q2", question: "Which question is most aligned with first-principles thinking?",
                options: ["How do competitors solve this?", "What has worked historically?", "What do we know for certain is true about this problem?", "What does the industry standard say?"],
                correctIndex: 2,
                explanation: "First principles requires identifying what you know is fundamentally true, not what convention or history suggests."),
            QuizQuestion(id: "s1_q3", question: "Elon Musk's battery breakthrough came from:",
                options: ["Hiring the best battery engineers", "Copying NASA's approach", "Breaking down battery cost to raw material prices", "Negotiating better supplier deals"],
                correctIndex: 2,
                explanation: "By asking 'what are batteries actually made of?' he bypassed the assumed price and found the fundamental cost."),
            QuizQuestion(id: "s1_q4", question: "Which of these is a 'first principle' (fundamental truth)?",
                options: ["Cars need four wheels", "Steel is stronger than plastic", "Matter is made of atoms", "Software must have a UI"],
                correctIndex: 2,
                explanation: "Matter being made of atoms is a physical fact. The others are conventions or context-dependent."),
            QuizQuestion(id: "s1_q5", question: "First-principles thinking is most useful when:",
                options: ["Following a well-established process", "Innovating in a space full of assumptions", "Replicating a proven business model", "Debugging known code errors"],
                correctIndex: 1,
                explanation: "It shines when existing approaches are locked in assumption — letting you find solutions others can't see."),
        ]),
        xpReward: 30,
        estimatedMinutes: 5
    )

    static let s1_lesson3 = Lesson(
        id: "s1_l3",
        title: "The Thinker's Toolkit",
        type: .text(pages: [
            LessonPage(id: "s1_l3_p1", heading: "Three Core Steps",
                body: "First-principles thinking has a repeatable structure:\n\n1. IDENTIFY — What problem am I really trying to solve?\n2. DECONSTRUCT — What do I assume is true? What is actually proven?\n3. RECONSTRUCT — Given only the proven truths, what's the best solution?",
                icon: "list.number", highlight: "Identify → Deconstruct → Reconstruct"),
            LessonPage(id: "s1_l3_p2", heading: "What It's Not",
                body: "First-principles thinking doesn't mean reinventing everything from scratch every time. It means knowing when to question the foundation.\n\nUse it when: you're stuck, when solutions seem impossibly expensive, when everyone says 'it can't be done,' or when you're entering a new domain.",
                icon: "xmark.circle", highlight: "Targeted skepticism, not perpetual doubt."),
        ]),
        xpReward: 15,
        estimatedMinutes: 2
    )

    // MARK: Stage 2 — Deconstruction
    static let stage2 = Stage(
        id: "stage2",
        number: 2,
        title: "Deconstruction",
        subtitle: "Break any belief down to its atoms",
        description: "Master the art of separating what you *know* from what you *assume* — the most critical skill in first-principles thinking.",
        icon: "square.split.2x2",
        colorHex: "3B82F6",
        lessons: [s2_lesson1, s2_lesson2, s2_lesson3],
        xpReward: 60,
        requiredStageIds: ["stage1"]
    )

    static let s2_lesson1 = Lesson(
        id: "s2_l1",
        title: "Facts vs Assumptions",
        type: .text(pages: [
            LessonPage(id: "s2_l1_p1", heading: "The Assumption Layer",
                body: "Every belief you hold rests on a stack of assumptions. Some are solid facts. Others are inherited opinions, cultural norms, or shortcuts that were convenient but never verified.\n\nDeconstruction is the process of pulling apart that stack and labeling each layer: \"Do I actually know this? Or am I assuming it?\"",
                icon: "square.split.2x2", highlight: "Inherited assumptions are invisible until you look for them."),
            LessonPage(id: "s2_l1_p2", heading: "The Ladder of Inference",
                body: "Psychologist Chris Argyris identified a 'ladder of inference' — we select data, add meaning, draw conclusions, adopt beliefs, and take actions — all in milliseconds.\n\nFirst principles pulls you off the ladder at the first rung: just the raw, observable data.",
                icon: "arrow.up.right.square", highlight: "Climb down the ladder. Start with raw data."),
            LessonPage(id: "s2_l1_p3", heading: "How to Deconstruct",
                body: "Take any statement. Ask:\n\n• What is this claiming?\n• What would have to be true for this to be true?\n• Which of those prerequisites are proven facts vs. assumptions?\n• Can I verify the assumptions? Can I eliminate them?\n\nPeel the onion until you hit bedrock.",
                icon: "magnifyingglass", highlight: "Keep asking: 'What would have to be true?'"),
        ]),
        xpReward: 20,
        estimatedMinutes: 4
    )

    static let s2_lesson2 = Lesson(
        id: "s2_l2",
        title: "Sort the Foundations",
        type: .dragDrop(scenario: DragDropScenario(
            instructions: "Sort each statement: is it a FUNDAMENTAL FACT (something we can verify and know is true) or an ASSUMPTION (something we believe but haven't confirmed)?",
            items: [
                DragDropItem(id: "dd1", text: "Water freezes at 0°C at standard pressure", isFundamentalFact: true),
                DragDropItem(id: "dd2", text: "Users always prefer simpler interfaces", isFundamentalFact: false),
                DragDropItem(id: "dd3", text: "Light travels at ~300,000 km/s in a vacuum", isFundamentalFact: true),
                DragDropItem(id: "dd4", text: "Good products need large marketing budgets", isFundamentalFact: false),
                DragDropItem(id: "dd5", text: "Supply chains always have at least 3 layers", isFundamentalFact: false),
                DragDropItem(id: "dd6", text: "Energy cannot be created or destroyed", isFundamentalFact: true),
                DragDropItem(id: "dd7", text: "Enterprise software must be expensive to be trusted", isFundamentalFact: false),
                DragDropItem(id: "dd8", text: "Humans need sleep to function", isFundamentalFact: true),
            ]
        )),
        xpReward: 35,
        estimatedMinutes: 6
    )

    static let s2_lesson3 = Lesson(
        id: "s2_l3",
        title: "Deconstruction Quiz",
        type: .quiz(questions: [
            QuizQuestion(id: "s2_q1", question: "Someone says 'We can't launch in Europe because regulations are too complex.' What should you ask first?",
                options: ["How complex exactly?", "Which specific regulations apply to our product?", "Should we hire a lawyer?", "What did other startups do?"],
                correctIndex: 1,
                explanation: "The first step is to identify the specific, concrete obstacle. 'Regulations are complex' is an assumption until you've listed the actual regulations."),
            QuizQuestion(id: "s2_q2", question: "Which of these is the MOST fundamental deconstruction of 'This project is impossible'?",
                options: ["It seems really hard", "List every specific constraint that makes it impossible", "Our team can't do it", "It's never been done before"],
                correctIndex: 1,
                explanation: "Listing specific, concrete constraints is deconstruction. Vague statements like 'seems hard' or 'never done' are just assumptions wearing the costume of facts."),
            QuizQuestion(id: "s2_q3", question: "What is the goal of deconstruction in first-principles thinking?",
                options: ["To prove existing solutions wrong", "To separate known facts from inherited assumptions", "To find the cheapest solution", "To eliminate all risk"],
                correctIndex: 1,
                explanation: "Deconstruction isn't about proving anyone wrong — it's about identifying which parts of a belief are solid and which parts are sand."),
            QuizQuestion(id: "s2_q4", question: "A product manager says 'Our customers always buy in Q4.' This is best classified as:",
                options: ["A first principle", "A testable hypothesis that may be an assumption", "An obvious fact", "An irrelevant detail"],
                correctIndex: 1,
                explanation: "Historical patterns are not laws. They may reflect past behavior but aren't guaranteed. It needs verification before being treated as a fundamental truth."),
            QuizQuestion(id: "s2_q5", question: "After deconstructing a belief and finding only assumptions remain, what's the right next step?",
                options: ["Trust the assumptions anyway", "Abandon the belief entirely", "Gather evidence to test or replace the assumptions", "Find someone who agrees with the assumptions"],
                correctIndex: 2,
                explanation: "Deconstruction reveals assumptions — the next step is to either verify them with evidence or replace them with better foundations."),
        ]),
        xpReward: 30,
        estimatedMinutes: 5
    )

    // MARK: Stage 3 — The 5 Whys
    static let stage3 = Stage(
        id: "stage3",
        number: 3,
        title: "The 5 Whys",
        subtitle: "Drill to the root of any problem",
        description: "Master the iterative questioning technique developed by Sakichi Toyoda that drove Toyota's quality revolution — and discover why problems are almost never what they first appear.",
        icon: "questionmark.circle",
        colorHex: "10B981",
        lessons: [s3_lesson1, s3_lesson2, s3_lesson3],
        xpReward: 70,
        requiredStageIds: ["stage2"]
    )

    static let s3_lesson1 = Lesson(
        id: "s3_l1",
        title: "Drilling to the Root",
        type: .text(pages: [
            LessonPage(id: "s3_l1_p1", heading: "The 5 Whys Technique",
                body: "Developed by Sakichi Toyoda and used throughout the Toyota Production System, the 5 Whys is simple: when a problem occurs, ask 'why?' — then ask 'why?' again for each answer, five times in a row.\n\nBy the fifth why, you typically find the root cause — not just a symptom.",
                icon: "questionmark.circle", highlight: "The symptom is never the problem. The root cause is."),
            LessonPage(id: "s3_l1_p2", heading: "A Classic Example",
                body: "Problem: The Jefferson Memorial was deteriorating faster than other monuments.\n\nWhy? Harsh cleaning chemicals. Why those? Bird droppings. Why so many birds? Lots of spiders (birds eat spiders). Why so many spiders? Lots of midges (spiders eat midges). Why so many midges? Lights attract them at dusk.\n\nSolution: Turn lights on later. Not: scrub harder.",
                icon: "building.columns", highlight: "Cleaning → Birds → Spiders → Midges → Lights. Adjust lights."),
            LessonPage(id: "s3_l1_p3", heading: "Rules for the 5 Whys",
                body: "1. Answer honestly — don't jump to solutions\n2. Each 'why' should address the previous answer, not the original problem\n3. Stop when you reach a cause you can actually change\n4. Sometimes you need 3 whys; sometimes 7\n5. Multiple chains may branch — follow each\n\nThe number '5' is a guide, not a rule.",
                icon: "list.number", highlight: "Follow each answer, don't loop back to the start."),
        ]),
        xpReward: 20,
        estimatedMinutes: 4
    )

    static let s3_lesson2 = Lesson(
        id: "s3_l2",
        title: "The 5 Whys Exercise",
        type: .fiveWhys(scenario: FiveWhysScenario(
            problem: "Your team keeps missing project deadlines.",
            whyPrompts: [
                "Why does the team miss deadlines?",
                "Why does the work take longer than estimated?",
                "Why are tasks poorly understood at the start?",
                "Why aren't requirements clarified upfront?",
                "Why doesn't the team ask clarifying questions?"
            ],
            guidanceAnswers: [
                "Tasks take longer than estimated",
                "Requirements aren't fully understood when work begins",
                "Tasks are assigned without enough context or discussion",
                "There's no structured process for requirements review",
                "The culture discourages 'looking uninformed' or there's time pressure"
            ],
            finalInsight: "The root cause isn't laziness or poor time management — it's a cultural or structural barrier to asking questions early. Fix: create psychological safety and a mandatory kick-off ritual for each task."
        )),
        xpReward: 40,
        estimatedMinutes: 8
    )

    static let s3_lesson3 = Lesson(
        id: "s3_l3",
        title: "5 Whys Mastery Quiz",
        type: .quiz(questions: [
            QuizQuestion(id: "s3_q1", question: "The 5 Whys technique was developed by:",
                options: ["W. Edwards Deming", "Sakichi Toyoda", "Peter Drucker", "Taiichi Ohno"],
                correctIndex: 1,
                explanation: "Sakichi Toyoda developed the 5 Whys, and it became a cornerstone of the Toyota Production System."),
            QuizQuestion(id: "s3_q2", question: "In a 5 Whys analysis, each 'why' should address:",
                options: ["The original problem", "The answer to the previous 'why'", "A potential solution", "An industry benchmark"],
                correctIndex: 1,
                explanation: "Each why drills into the previous answer, not the starting problem. This is what makes it a chain rather than just repeated complaining."),
            QuizQuestion(id: "s3_q3", question: "When should you stop asking 'why'?",
                options: ["After exactly 5 questions", "When you reach a cause you can actually change", "When no one can answer", "When the original problem is restated"],
                correctIndex: 1,
                explanation: "The goal is reaching an actionable root cause. That might happen at why #3 or why #8 — 5 is a heuristic, not a law."),
            QuizQuestion(id: "s3_q4", question: "Which is a symptom-level 'fix' that the 5 Whys would help you avoid?",
                options: ["Changing team culture", "Buying new equipment to stop a machine breakdown", "Redesigning a process", "Training managers on root cause analysis"],
                correctIndex: 1,
                explanation: "Buying new equipment might treat the symptom. The 5 Whys would ask *why* it broke down — and might reveal the real issue is improper maintenance scheduling."),
            QuizQuestion(id: "s3_q5", question: "A 5 Whys chain can legitimately have multiple branches when:",
                options: ["You don't like the first answer", "Multiple causes contribute to the same effect", "You run out of whys", "The original problem is vague"],
                correctIndex: 1,
                explanation: "Real-world problems often have multiple contributing causes. Each should be traced to its own root — giving you a richer and more complete fix."),
        ]),
        xpReward: 30,
        estimatedMinutes: 5
    )

    // MARK: Stage 4 — Rebuilding from Scratch
    static let stage4 = Stage(
        id: "stage4",
        number: 4,
        title: "Rebuilding from Scratch",
        subtitle: "Design the solution that should exist",
        description: "Once you've deconstructed a problem to its fundamentals, the real work begins: constructing a solution that actually fits the underlying reality — not the inherited one.",
        icon: "wrench.and.screwdriver",
        colorHex: "F59E0B",
        lessons: [s4_lesson1, s4_lesson2, s4_lesson3],
        xpReward: 80,
        requiredStageIds: ["stage3"]
    )

    static let s4_lesson1 = Lesson(
        id: "s4_l1",
        title: "Reconstruction Principles",
        type: .text(pages: [
            LessonPage(id: "s4_l1_p1", heading: "Building Up from Bedrock",
                body: "After you've stripped a problem to its fundamental truths, you face a blank canvas. This is where most people flinch — it's easier to copy existing solutions.\n\nReconstruction means designing the ideal solution given *only* what you know is true — no conventions, no legacy constraints, no 'that's how it's done.'",
                icon: "hammer", highlight: "The blank canvas is a privilege, not a threat."),
            LessonPage(id: "s4_l1_p2", heading: "The SpaceX Rocket Lesson",
                body: "SpaceX engineers were told rockets cost $65M per launch. Musk's team broke it down: what are rockets made of? Aerospace-grade aluminum, titanium, copper, carbon fiber — raw material cost ~$2M.\n\nBy rebuilding the manufacturing process from scratch — vertical integration, reusing parts, iterating rapidly — they got to $6M per launch. A 10x reduction.",
                icon: "rocket", highlight: "Conventional cost: $65M. First-principles cost: $6M."),
            LessonPage(id: "s4_l1_p3", heading: "The Reconstruction Process",
                body: "Step 1: State your fundamental constraints (physical laws, hard resource limits)\nStep 2: State your goal in its most basic form\nStep 3: Generate solutions using only those constraints\nStep 4: Test each solution against the constraints\nStep 5: Iterate\n\nIgnore solutions that 'everyone uses' unless they pass the constraint test.",
                icon: "list.bullet.clipboard", highlight: "Constraints are your allies — they define the solution space."),
        ]),
        xpReward: 20,
        estimatedMinutes: 4
    )

    static let s4_lesson2 = Lesson(
        id: "s4_l2",
        title: "Your Personal Belief Lab",
        type: .reflection(prompt: ReflectionPrompt(
            prompt: "Choose a belief you hold about your own limitations — something you 'can't' do or a ceiling you've accepted. Apply first-principles deconstruction to it.",
            subPrompts: [
                "State the belief clearly (e.g., 'I can't learn to code')",
                "List every assumption inside that belief",
                "Which of those assumptions are actually proven facts vs. inherited stories?",
                "Given only the proven facts, what would you design as a path forward?"
            ],
            sampleAnswer: "Belief: 'I'm not creative.' Assumptions: creativity is innate, I've never created anything great, creative people are born not made. Facts: creativity is trainable (research-backed), I haven't systematically practiced creative output. Redesign: treat creativity as a skill with deliberate practice — 15 min/day of creative writing or design."
        )),
        xpReward: 40,
        estimatedMinutes: 10
    )

    static let s4_lesson3 = Lesson(
        id: "s4_l3",
        title: "Rebuilder's Quiz",
        type: .quiz(questions: [
            QuizQuestion(id: "s4_q1", question: "When rebuilding from scratch, what should you use as your starting constraints?",
                options: ["Industry best practices", "Competitor approaches", "Fundamental physical and logical truths", "What your team already knows how to do"],
                correctIndex: 2,
                explanation: "Reconstruction starts from what is fundamentally true — not what convention dictates."),
            QuizQuestion(id: "s4_q2", question: "SpaceX reduced rocket launch cost from $65M to ~$6M mainly by:",
                options: ["Getting cheaper suppliers", "Negotiating government contracts", "Rebuilding the manufacturing process from fundamental cost components", "Reducing safety standards"],
                correctIndex: 2,
                explanation: "They started from raw material costs and rebuilt the process — vertical integration, reusability, rapid iteration — rather than optimizing an existing process."),
            QuizQuestion(id: "s4_q3", question: "A key risk in reconstruction is:",
                options: ["Creating too many options", "Missing hidden constraints that aren't immediately obvious", "Moving too slowly", "Being too creative"],
                correctIndex: 1,
                explanation: "Physical laws, regulatory requirements, or human psychology can be non-obvious constraints. Reconstruction requires identifying all constraints, not just obvious ones."),
            QuizQuestion(id: "s4_q4", question: "Which reconstructed solution is most aligned with first principles?",
                options: ["Copying Uber's model for our new marketplace", "Designing a marketplace based on the specific friction points we've proven exist for our users", "Building the most technically sophisticated platform", "Launching fast with whatever stack the team knows"],
                correctIndex: 1,
                explanation: "The only valid starting point is the actual, proven problem — not someone else's solution or technical convenience."),
            QuizQuestion(id: "s4_q5", question: "The reflection exercise (applying first principles to personal beliefs) is powerful because:",
                options: ["It's faster than objective analysis", "Personal beliefs often have the most unexamined assumptions", "It avoids the need for data", "It confirms existing decisions"],
                correctIndex: 1,
                explanation: "Our most limiting beliefs are often the ones we've questioned least. First principles is especially powerful when turned inward."),
        ]),
        xpReward: 30,
        estimatedMinutes: 5
    )

    // MARK: Stage 5 — Real-World Application (Mastery)
    static let stage5 = Stage(
        id: "stage5",
        number: 5,
        title: "Real-World Mastery",
        subtitle: "Apply first principles at full power",
        description: "The final stage. Case studies from history's greatest first-principles thinkers, then your ultimate test: a full end-to-end analysis under time pressure.",
        icon: "crown.fill",
        colorHex: "EF4444",
        lessons: [s5_lesson1, s5_lesson2, s5_lesson3],
        xpReward: 100,
        requiredStageIds: ["stage4"]
    )

    static let s5_lesson1 = Lesson(
        id: "s5_l1",
        title: "Giants of First Principles",
        type: .caseStudy(content: CaseStudy(
            title: "How First Principles Changed the World",
            context: "Throughout history, the breakthroughs that redefined industries came not from incremental improvement but from someone willing to question the foundation entirely.",
            conventionalApproach: "Before these breakthroughs, the conventional approach was: accept current constraints as fixed, optimize within them, and assume the existing model is essentially correct.",
            firstPrinciplesApproach: "Each innovator asked: 'What do I actually know is true? What if the constraints everyone accepts... aren't actually constraints?' They built solutions from the answer to that question.",
            result: "The result: rockets that land themselves, batteries cheap enough for mass-market EVs, computers that fit in a pocket, and vaccines developed in under a year.",
            quiz: [
                QuizQuestion(id: "s5_cs_q1", question: "James Watt improved the steam engine by:",
                    options: ["Making it bigger", "Identifying that heat loss was the fundamental inefficiency and redesigning accordingly", "Copying a French design", "Adding more coal"],
                    correctIndex: 1,
                    explanation: "Watt identified the fundamental physics problem — heat loss in condensation — and added a separate condenser. A textbook first-principles fix."),
                QuizQuestion(id: "s5_cs_q2", question: "The Wright Brothers succeeded over better-funded teams because they:",
                    options: ["Had a bigger budget", "Hired the best engineers", "Focused on the fundamental problem of control, not just lift", "Were first to try"],
                    correctIndex: 2,
                    explanation: "Others chased more powerful engines. The Wrights identified that control and balance were the unsolved fundamental problems — and solved those first."),
                QuizQuestion(id: "s5_cs_q3", question: "COVID-19 mRNA vaccines were developed in ~11 months rather than years because:",
                    options: ["They skipped safety testing", "The fundamental technology (mRNA) had been studied for decades; only the target changed", "They had more funding", "The virus was simpler than others"],
                    correctIndex: 1,
                    explanation: "The first-principles foundation (mRNA delivery) was already proven. Scientists only needed to update the target sequence — dramatically compressing timelines."),
            ]
        )),
        xpReward: 40,
        estimatedMinutes: 8
    )

    static let s5_lesson2 = Lesson(
        id: "s5_l2",
        title: "Full Analysis Exercise",
        type: .reflection(prompt: ReflectionPrompt(
            prompt: "Apply complete first-principles analysis to this real problem: 'Higher education costs have tripled in 30 years while educational outcomes haven't improved proportionally. How would you redesign it?'",
            subPrompts: [
                "What is the fundamental goal of education? (Not 'going to college' — the actual goal)",
                "What do we know is fundamentally true about how humans learn?",
                "Which current features of universities are assumptions vs. necessities?",
                "Given only the fundamentals, what would a rebuilt education system look like?"
            ],
            sampleAnswer: "Fundamental goal: skill acquisition, critical thinking, network, signal to employers. Fundamentals of learning: spaced repetition, practice with feedback, motivation, community. Current assumptions: physical campus, 4-year degree, lecture format, credential gatekeeping. Reconstructed: project-based cohort learning, competency credentials, hybrid online/in-person for network, employer partnerships for direct signaling."
        )),
        xpReward: 50,
        estimatedMinutes: 15
    )

    static let s5_lesson3 = Lesson(
        id: "s5_l3",
        title: "Boss Challenge",
        type: .bossChallenge(challenge: BossChallenge(
            title: "The Grand Master Test",
            scenario: "A city's public transit system has falling ridership despite increasing subsidies. Conventional fixes (more buses, cheaper fares) haven't worked. Apply complete first-principles thinking.",
            timeLimitSeconds: 300,
            steps: [
                ChallengeStep(id: "bc1", instruction: "State the fundamental goal of public transit in one sentence.", placeholder: "The fundamental goal is...", hint: "Think about what transit is *for* — not what it currently does"),
                ChallengeStep(id: "bc2", instruction: "List 3 assumptions embedded in the current approach that may be wrong.", placeholder: "Assumption 1: ...", hint: "Think about assumptions about routes, frequency, user behavior, funding"),
                ChallengeStep(id: "bc3", instruction: "What do you know is fundamentally true about why people choose transportation modes?", placeholder: "People fundamentally choose transport based on...", hint: "Think about time, cost, reliability, comfort, flexibility"),
                ChallengeStep(id: "bc4", instruction: "Given only those fundamentals, propose one radical redesign.", placeholder: "A first-principles redesign would be...", hint: "Don't optimize the current system — imagine it didn't exist and you're starting fresh"),
            ]
        )),
        xpReward: 75,
        estimatedMinutes: 10
    )
}
