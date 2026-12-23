import '../entities/permission.dart';
import '../entities/project_enums.dart';
import '../entities/task_enums.dart';

/// Content of the demo workspace created by `make seed` (`seedDemo`).
/// Users are referred to by number (1 = `user1@gmail.com`), departments by
/// index in [demoDepartments], dates in days from the day of the seed.
const demoAdminEmail = 'admin@admin.com';

/// The password of every demo account.
const demoPassword = 'useruser';

class DemoUser {
  const DemoUser(
    this.name,
    this.email, {
    required this.department,
    required this.permissions,
  });

  final String name;
  final String email;
  final int department;
  final Set<Permission> permissions;
}

class DemoTask {
  const DemoTask(
    this.title, {
    required this.status,
    required this.priority,
    this.description,
    this.due,
    this.user,
  });

  final String title;
  final String? description;
  final TaskStatus status;
  final TaskPriority priority;
  final int? due;
  final int? user;
}

class DemoProject {
  const DemoProject(
    this.name, {
    required this.description,
    required this.status,
    required this.priority,
    required this.start,
    required this.due,
    required this.department,
    required this.lead,
    required this.tasks,
  });

  final String name;
  final String description;
  final ProjectStatus status;
  final ProjectPriority priority;
  final int start;
  final int due;
  final int department;
  final int lead;
  final List<DemoTask> tasks;
}

const demoDepartments = [
  (name: 'Engineering', description: 'Builds and runs the products.'),
  (name: 'Design & Marketing', description: 'Brand, website and campaigns.'),
  (name: 'Human Resources', description: 'Hiring, training and people.'),
  (name: 'Finance', description: 'Budget, invoices and reporting.'),
  (name: 'Customer Support', description: 'Helps customers every day.'),
];

const demoUsers = [
  // Everything on projects and tasks, sees the team.
  DemoUser(
    'User 1',
    'user1@gmail.com',
    department: 0,
    permissions: {
      Permission.projectsViewAll,
      Permission.projectsCreate,
      Permission.projectsUpdate,
      Permission.projectsDelete,
      Permission.tasksViewAll,
      Permission.tasksCreate,
      Permission.tasksUpdate,
      Permission.tasksDelete,
      Permission.usersView,
      Permission.inbox,
    },
  ),
  // Manages people; only their own projects and tasks.
  DemoUser(
    'User 2',
    'user2@gmail.com',
    department: 2,
    permissions: {
      Permission.usersView,
      Permission.usersCreate,
      Permission.usersUpdate,
      Permission.usersDelete,
      Permission.inbox,
    },
  ),
  // Sees all projects and tasks, creates and edits tasks.
  DemoUser(
    'User 3',
    'user3@gmail.com',
    department: 0,
    permissions: {
      Permission.projectsViewAll,
      Permission.tasksViewAll,
      Permission.tasksCreate,
      Permission.tasksUpdate,
      Permission.inbox,
    },
  ),
  // Only the inbox, and their own work read-only (what a new user gets).
  DemoUser(
    'User 4',
    'user4@gmail.com',
    department: 3,
    permissions: {Permission.inbox},
  ),
  // No permission at all: own work read-only, no inbox.
  DemoUser('User 5', 'user5@gmail.com', department: 4, permissions: {}),
];

const demoProjects = [
  DemoProject(
    'Website Redesign',
    description: 'New marketing site with a faster, mobile-first design.',
    status: ProjectStatus.active,
    priority: ProjectPriority.high,
    start: -30,
    due: 30,
    department: 1,
    lead: 1,
    tasks: [
      DemoTask(
        'Audit the current website',
        status: TaskStatus.done,
        priority: TaskPriority.medium,
        description: 'List slow pages, broken links and outdated content.',
        due: -25,
        user: 2,
      ),
      DemoTask(
        'Design the new homepage',
        status: TaskStatus.done,
        priority: TaskPriority.high,
        description: 'Desktop and mobile mockups, light and dark.',
        due: -14,
        user: 3,
      ),
      DemoTask(
        'Set up the design tokens',
        status: TaskStatus.done,
        priority: TaskPriority.medium,
        description: 'Colours, spacing and typography shared with the app.',
        due: -10,
        user: 3,
      ),
      DemoTask(
        'Build the navigation bar',
        status: TaskStatus.inReview,
        priority: TaskPriority.medium,
        description: 'Sticky header with a mobile menu.',
        due: 1,
        user: 3,
      ),
      DemoTask(
        'Implement the pricing page',
        status: TaskStatus.inProgress,
        priority: TaskPriority.high,
        due: 4,
        user: 4,
      ),
      DemoTask(
        'Migrate blog posts',
        status: TaskStatus.inProgress,
        priority: TaskPriority.low,
        description: 'Around 80 posts, keep the old URLs working.',
        due: 12,
        user: 5,
      ),
      DemoTask(
        'Fix contact form errors',
        status: TaskStatus.todo,
        priority: TaskPriority.urgent,
        description: 'Messages with attachments fail silently.',
        due: -2,
        user: 4,
      ),
      DemoTask(
        'Add cookie consent banner',
        status: TaskStatus.todo,
        priority: TaskPriority.medium,
        due: 9,
      ),
      DemoTask(
        'Improve page speed score',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        description: 'Target: 90+ on mobile.',
        due: 18,
        user: 3,
      ),
      DemoTask(
        'Write SEO descriptions',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        description: 'Title and description for every public page.',
        user: 5,
      ),
    ],
  ),
  DemoProject(
    'Mobile App Launch',
    description: 'First public release on iOS and Android.',
    status: ProjectStatus.planning,
    priority: ProjectPriority.urgent,
    start: -5,
    due: 75,
    department: 0,
    lead: 3,
    tasks: [
      DemoTask(
        'Define the MVP scope',
        status: TaskStatus.done,
        priority: TaskPriority.urgent,
        description: 'Agree on what ships in version 1.0.',
        due: -3,
        user: 1,
      ),
      DemoTask(
        'Choose the push provider',
        status: TaskStatus.inReview,
        priority: TaskPriority.medium,
        description: 'Compare price, limits and delivery reports.',
        due: 2,
        user: 3,
      ),
      DemoTask(
        'Create the login screen',
        status: TaskStatus.inProgress,
        priority: TaskPriority.high,
        description: 'Email and password, with a reset link.',
        due: 5,
        user: 3,
      ),
      DemoTask(
        'Add offline mode',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        description: 'Tasks stay readable without a connection.',
        due: 30,
        user: 3,
      ),
      DemoTask(
        'Prepare store screenshots',
        status: TaskStatus.todo,
        priority: TaskPriority.medium,
        description: 'Six per store, in English and French.',
        due: 45,
        user: 2,
      ),
      DemoTask(
        'Write the privacy policy',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        due: 25,
      ),
      DemoTask(
        'Set up crash reporting',
        status: TaskStatus.inProgress,
        priority: TaskPriority.medium,
        due: 7,
        user: 4,
      ),
      DemoTask(
        'Recruit beta testers',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        description: 'At least 50 people on both platforms.',
        due: 40,
        user: 5,
      ),
      DemoTask(
        'Test on small screens',
        status: TaskStatus.todo,
        priority: TaskPriority.medium,
        description: 'Phones 360 px wide and below.',
        due: 50,
        user: 4,
      ),
      DemoTask(
        'Plan the launch day',
        status: TaskStatus.todo,
        priority: TaskPriority.urgent,
        description: 'Checklist, owners and rollback plan.',
        due: 70,
        user: 1,
      ),
    ],
  ),
  DemoProject(
    'Customer Support Portal',
    description: 'Self-service help center and ticket tracking.',
    status: ProjectStatus.onHold,
    priority: ProjectPriority.medium,
    start: -60,
    due: 20,
    department: 4,
    lead: 2,
    tasks: [
      DemoTask(
        'Interview support agents',
        status: TaskStatus.done,
        priority: TaskPriority.medium,
        description: 'Five interviews of 30 minutes.',
        due: -50,
        user: 2,
      ),
      DemoTask(
        'Map the ticket workflow',
        status: TaskStatus.done,
        priority: TaskPriority.high,
        description: 'From opening to closing, with escalations.',
        due: -40,
        user: 1,
      ),
      DemoTask(
        'Write the top 20 articles',
        status: TaskStatus.inProgress,
        priority: TaskPriority.medium,
        description: 'Based on the most frequent questions.',
        due: -4,
        user: 5,
      ),
      DemoTask(
        'Connect the email inbox',
        status: TaskStatus.inReview,
        priority: TaskPriority.high,
        description: 'Incoming emails become tickets.',
        due: 3,
        user: 3,
      ),
      DemoTask(
        'Design the ticket list',
        status: TaskStatus.done,
        priority: TaskPriority.low,
        due: -35,
        user: 4,
      ),
      DemoTask(
        'Add satisfaction survey',
        status: TaskStatus.todo,
        priority: TaskPriority.low,
        description: 'One question after a ticket is closed.',
        due: 20,
      ),
      DemoTask(
        'Define response time targets',
        status: TaskStatus.todo,
        priority: TaskPriority.urgent,
        description: 'By priority, agreed with management.',
        due: 0,
        user: 2,
      ),
      DemoTask(
        'Import existing tickets',
        status: TaskStatus.todo,
        priority: TaskPriority.high,
        description: 'About 4,000 rows from the old tool.',
        due: 15,
        user: 3,
      ),
      DemoTask(
        'Train the support team',
        status: TaskStatus.todo,
        priority: TaskPriority.medium,
        description: 'Two sessions of one hour.',
        due: 19,
        user: 2,
      ),
      DemoTask(
        'Set up canned replies',
        status: TaskStatus.inProgress,
        priority: TaskPriority.low,
        user: 5,
      ),
    ],
  ),
  DemoProject(
    'Annual Budget Review',
    description: "Close last year's numbers and plan the next budget.",
    status: ProjectStatus.completed,
    priority: ProjectPriority.low,
    start: -90,
    due: -10,
    department: 3,
    lead: 1,
    tasks: [
      DemoTask(
        'Collect department expenses',
        status: TaskStatus.done,
        priority: TaskPriority.high,
        description: 'One file per department.',
        due: -80,
        user: 2,
      ),
      DemoTask(
        'Check supplier invoices',
        status: TaskStatus.done,
        priority: TaskPriority.medium,
        description: 'Match invoices with purchase orders.',
        due: -70,
        user: 4,
      ),
      DemoTask(
        'Review software licences',
        status: TaskStatus.done,
        priority: TaskPriority.medium,
        description: 'Cancel the ones nobody uses.',
        due: -60,
        user: 3,
      ),
      DemoTask(
        'Forecast hiring costs',
        status: TaskStatus.done,
        priority: TaskPriority.high,
        due: -50,
        user: 2,
      ),
      DemoTask(
        'Compare with last year',
        status: TaskStatus.done,
        priority: TaskPriority.medium,
        description: 'Explain every gap above 10%.',
        due: -45,
        user: 1,
      ),
      DemoTask(
        'Draft the budget report',
        status: TaskStatus.done,
        priority: TaskPriority.high,
        due: -35,
        user: 1,
      ),
      DemoTask(
        'Present to management',
        status: TaskStatus.done,
        priority: TaskPriority.urgent,
        description: 'Slides and a one-page summary.',
        due: -20,
        user: 1,
      ),
      DemoTask(
        'Apply requested changes',
        status: TaskStatus.done,
        priority: TaskPriority.medium,
        due: -15,
        user: 5,
      ),
      DemoTask(
        'Publish the final budget',
        status: TaskStatus.done,
        priority: TaskPriority.high,
        description: 'Share it with every department head.',
        due: -10,
        user: 1,
      ),
      DemoTask(
        'Archive source documents',
        status: TaskStatus.inReview,
        priority: TaskPriority.low,
        description: 'Keep for ten years.',
        user: 4,
      ),
    ],
  ),
];

/// Tasks without a project.
const demoStandaloneTasks = [
  DemoTask(
    'Renew the domain name',
    status: TaskStatus.todo,
    priority: TaskPriority.urgent,
    description: 'Expires soon, auto-renewal is off.',
    due: 2,
    user: 1,
  ),
  DemoTask(
    'Order new laptops',
    status: TaskStatus.inProgress,
    priority: TaskPriority.medium,
    description: 'Three machines for the new starters.',
    due: 6,
    user: 4,
  ),
  DemoTask(
    'Update the team handbook',
    status: TaskStatus.todo,
    priority: TaskPriority.low,
    description: 'Remote work and holiday rules changed.',
    due: 21,
    user: 2,
  ),
  DemoTask(
    'Prepare the monthly newsletter',
    status: TaskStatus.inReview,
    priority: TaskPriority.medium,
    due: 1,
    user: 5,
  ),
  DemoTask(
    'Back up the shared drive',
    status: TaskStatus.done,
    priority: TaskPriority.high,
    description: 'Verify that a restore works too.',
    due: -1,
    user: 3,
  ),
  DemoTask(
    'Book the meeting room',
    status: TaskStatus.done,
    priority: TaskPriority.low,
    description: 'Quarterly meeting, 12 people.',
    due: -6,
    user: 5,
  ),
  DemoTask(
    'Clean up old accounts',
    status: TaskStatus.todo,
    priority: TaskPriority.high,
    description: 'Remove access for people who left.',
    due: -3,
    user: 2,
  ),
  DemoTask(
    'Plan the team lunch',
    status: TaskStatus.todo,
    priority: TaskPriority.low,
  ),
  DemoTask(
    'Review security alerts',
    status: TaskStatus.inProgress,
    priority: TaskPriority.urgent,
    description: 'Weekly check of the dependency report.',
    due: 0,
    user: 3,
  ),
  DemoTask(
    'Collect training wishes',
    status: TaskStatus.todo,
    priority: TaskPriority.medium,
    description: 'One course per person this year.',
    due: 14,
  ),
];
