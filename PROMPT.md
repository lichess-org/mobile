# **Technical Implementation Report: Lichess Mobile Issue #3004**

## **Building a Native Opening Search and Opening Name Tree in Flutter**

## **1. Project overview**

### **What are we trying to build?**

The goal of issue [#3004 – Native version of lichess.org/opening](https://github.com/lichess-org/mobile/issues/3004?utm_source=chatgpt.com) is to bring the website's opening catalogue experience into the Lichess mobile application.

The important distinction is that **the mobile application already has an Opening Explorer, but it does not currently provide the same searchable opening catalogue and hierarchical opening-name browser as the website.**

These are two related but different features:

| Existing functionality                     | Missing functionality                                            |
| ------------------------------------------ | ---------------------------------------------------------------- |
| Explore games played from a chess position | Search for an opening by name                                    |
| View opening statistics                    | Search by ECO code                                               |
| View popular continuations                 | Browse openings by family and variation                          |
| Query game databases using a FEN position  | Select a named opening and load its corresponding chess position |

The task is therefore not to build an entirely new chess application or replace the existing Opening Explorer.

It is to build a new opening-catalogue interface that connects to the chess functionality already implemented in mobile.

### **The intended user experience**

A user should be able to:

1. Open an opening-search interface in the Lichess mobile app.
2. Search for an opening using its name, ECO code, or potentially its moves.
3. Browse a hierarchical list of openings organized into families and variations.
4. Expand and collapse opening categories.
5. Select an individual opening.
6. See the corresponding chess position on the existing mobile chessboard.
7. Explore statistics and continuations using the existing Opening Explorer.

## **2. Understanding the existing architecture**

There are two repositories involved:

- **Lila (web):** Contains the existing opening-search and opening-tree implementation. This is the behavioral reference.
- **Mobile (Flutter):** Contains the application where the new feature will be implemented.

The goal is to reuse the existing behavior and data wherever possible, not to copy the web implementation literally.

### **2.1 The web implementation: Lila**

The web implementation is located in the Lila repository, primarily in:

`lila/modules/opening/`

There are three important pieces.

| File                  | Responsibility                       | What mobile should learn from it                      |
| --------------------- | ------------------------------------ | ----------------------------------------------------- |
| `OpeningSearch.scala` | Searches the opening catalogue       | How to match and rank search results                  |
| `OpeningTree.scala`   | Builds the hierarchical opening tree | How to organize openings into families and variations |
| `NameSection.scala`   | Splits and formats opening names     | How to determine parent and child sections            |

Other important files:

- `Opening.scala`: Handles the `/opening` and `/opening/tree` web routes.
- `OpeningUi.scala`: Displays search results and the expandable tree.
- `OpeningQuery.scala`: Resolves an opening and its moves into a chess position.
- `OpeningBits.scala`: Handles opening URLs and move sequences.

**Important:** Do not attempt to copy these Scala files directly into the Flutter repository. Flutter uses Dart, and the website's HTML rendering cannot be reused as a Flutter interface.

Instead, study the algorithms and reproduce their behavior in Dart.

#### **How web search works**

The website uses `OpeningSearch.scala`.

Its search process is approximately:

1. Retrieve the opening records from `OpeningDb.shortestLines`.
2. Examine the opening's name, key, ECO code, and first moves.
3. Tokenize the information into searchable terms.
4. Compare the user's query against those terms.
5. Rank the matching results.
6. Return up to 32 results.
7. Cache search results.

The website can therefore search using more than just an opening's name.

For example, a user might search for:

- `Queen's Gambit Declined`
- `D30`
- A sequence of chess moves.

The mobile implementation should use this as its behavioral reference. It does not necessarily need to reproduce the web ranking algorithm perfectly in its first version.&#x20;

#### **How the web opening tree works**

The website uses `OpeningTree.scala`.

It takes the opening records and organizes them into a hierarchy.

For example, conceptually:

```
Queen's Gambit
│
├── Queen's Gambit Accepted
│
├── Queen's Gambit Declined
│   │
│   ├── Orthodox Defense
│   │
│   ├── Semi-Slav Defense
│   │
│   └── Exchange Variation
│
└── Catalan Opening
```

This is an illustrative hierarchy, not a guarantee of the exact records or parent-child relationships in the catalogue.

The important concept is that the tree is built from opening names, rather than simply displaying a flat list of database records.

The website:

1. Retrieves opening names.
2. Splits names into family and variation sections.
3. Creates intermediate tree nodes.
4. Attaches opening records to appropriate sections.
5. Displays the hierarchy using expandable HTML `details` and `summary` elements.

Mobile should reproduce the hierarchy using Flutter widgets such as expandable lists or a custom tree component.

### **2.2 The mobile implementation: Flutter**

The mobile repository already contains much of the functionality needed to implement this feature.

The following existing files are especially important.

**A. Opening Explorer interface**

lib/src/view/explorer/

- `opening_explorer_screen.dart`
- `opening_explorer_view.dart`
- `opening_explorer_widgets.dart`

These files show how the existing Opening Explorer is displayed.

**B. Opening data and database access**

lib/src/model/explorer/ and lib/src/db/

- `opening_explorer.dart`
- `opening_explorer_repository.dart`
- `openings_database.dart`

These files explain how the app retrieves opening information and accesses its bundled SQLite database.

**C. Opening service**

lib/src/service/

\- `opening_service.dart`

This is particularly important because it already provides opening lookup functionality based on a chess position.

**D. Chessboard and position handling**

lib/src/view/analysis/ and lib/src/model/common/

- `game_analysis_board.dart`
- `chess.dart`
- `node.dart`
- `uci.dart`

These files provide existing chess-position handling and board functionality.

#### **What the mobile app already does**

The current Opening Explorer works primarily from a chess position.

Its general process is:

1. Obtain the current chess position.
2. Convert that position into a FEN string.
3. Query the opening database or explorer API.
4. Retrieve statistics and possible continuations.
5. Display the information.

The mobile database is accessed through `OpeningService.fetchFromFen()`.

This is different from what issue #3004 requires.

The new feature needs to begin with an opening name or ECO code, retrieve the corresponding opening record, and then calculate the chess position.

In other words, the direction of the data flow needs to be reversed.

#### **Existing chess functionality to reuse**

The following existing components should prevent you from needing to implement chess rules yourself.

| Component           | Purpose                                                        |
| ------------------- | -------------------------------------------------------------- |
| `dartchess`         | Parses chess positions and processes moves                     |
| `Position`          | Represents a chess position                                    |
| `Setup.parseFen`    | Parses a FEN string                                            |
| `Move`              | Represents a chess move                                        |
| `UCIMove`           | Represents a move in UCI notation                              |
| `FullOpening`       | Contains opening information, including move and position data |
| `GameAnalysisBoard` | Displays an interactive chessboard                             |
| `SmallBoardPreview` | Displays a smaller, static board preview                       |

For example, if the user selects an opening, the application should be able to retrieve its UCI moves, apply them using `dartchess`, calculate the resulting position, and pass that position to the existing board.

This means you should not implement a second chess engine or write your own move-validation system.

## **3. The most important technical decision: Where does the opening data come from?**

This is arguably the most important architectural decision in the project.

Before implementing the search interface, determine whether the existing mobile SQLite database contains all the information necessary to reproduce the website's opening catalogue.

### **3.1 Understanding the two databases**

The web and mobile repositories currently use different opening-data implementations.

**Web application**

**Scalachess OpeningDb**

Canonical opening catalogue used by Lila

**OpeningSearch**

Name and ECO search

**OpeningTree**

Name hierarchy

**Mobile application**

**Bundled SQLite opening database**

Existing local opening records

**OpeningService**

Position-based lookup

**Opening Explorer**

Statistics and continuations

The web application obtains its canonical opening catalogue from Scalachess's `OpeningDb`.

The mobile application has its own bundled SQLite database, generated using the `lichess-org/chess-openings` dataset.

The existing mobile `FullOpening` model contains fields including:

- Opening name
- ECO code
- SAN/PGN moves
- UCI moves
- Position information

However, **we have not established that the mobile database contains exactly the same records as Scalachess's catalogue.**

This is important because a database can contain the correct fields but still be missing some opening names or variations.

### **3.2 Recommended decision: Reuse the mobile SQLite database first**

The recommended approach is to use the existing mobile database for the initial implementation.

Why?

1. The data is already bundled with the application.
2. The app does not need to make additional network requests to search.
3. The existing database infrastructure can be extended.
4. The `FullOpening` model already contains much of the information required.
5. The implementation can work offline.
6. It avoids introducing a new backend API unnecessarily.

The proposed approach is:

**Extend the existing SQLite database functionality to support opening-name and ECO-code searches, then construct the opening tree locally.**

Do not immediately introduce another database, API, or external service.

## **4. Step-by-step implementation guide**

**Deliverable:** A working local application and a basic understanding of how the existing Opening Explorer works.

### **Phase 1: Investigate the existing opening database**

Goal: Verify that the existing data supports the new feature

Do this before implementing the search screen.

**Step 1. Find the opening model**

Search for:

```
FullOpening
```

Inspect its definition.

Determine which fields are available and how they are represented.

For example, you should establish whether an opening record provides:

```
name
eco
pgn
uci
fen
```

These are examples of the relevant information, not instructions to create a new model if one already exists.

**Step 2. Inspect the SQLite database**

Open:

```
lib/src/db/openings_database.dart
```

Understand:

- How the database is initialized.
- Where the database asset is stored.
- Which tables exist.
- Which columns are available.
- How existing queries are executed.

Do not modify the database schema yet.

First, determine whether the information is already available.

**Step 3. Inspect the database-generation script**

Find:

```
scripts/update_openings_db.py
```

This script documents how the bundled database is generated.

Determine:

- Which source dataset it downloads or reads.
- How opening records are transformed.
- Which fields are stored.
- Whether duplicate opening records are retained.
- Whether the dataset includes all required variations.

**Step 4. Test whether name-based lookup is possible**

The existing service primarily searches by position.

You need to determine whether the underlying database can also support queries such as:

```
SELECT *
FROM openings
WHERE name LIKE '%Queen%';
```

This is an illustrative query. Use the actual table and column names discovered in the project.

Try searching for a few known openings:

- Queen's Gambit
- Sicilian Defense
- French Defense
- King's Indian Defense

Also test ECO-code searches.

**Step 5. Compare the mobile catalogue against the web catalogue**

This is an important validation step.

The mobile database comes from `lichess-org/chess-openings`, while Lila uses Scalachess's `OpeningDb`.

Compare:

- Number of opening records.
- Opening names.
- ECO codes.
- Move sequences.
- Duplicate names.
- Missing variations.
- Differences in naming conventions.

Do not compare only the number of rows. Two databases can have the same number of records but contain different openings.

The comparison should produce a short report identifying whether the existing mobile database is sufficiently complete.

**Deliverable:** A documented decision about whether the existing SQLite database can support the feature without modification.

### **Phase 2: Implement opening-name search**

Goal: Search openings by name and ECO code

Once the database investigation is complete, implement the search functionality.

**Step 1. Decide where search logic belongs**

The database queries should not be written directly inside Flutter widgets.

Instead, extend the existing opening service or introduce a dedicated repository.

For example:

```
lib/src/service/opening_service.dart
```

or:

```
lib/src/model/explorer/opening_catalogue_repository.dart
```

The second filename is a suggested organization, not an existing project file.

A repository is responsible for retrieving data. A widget is responsible for displaying it.

Keeping those responsibilities separate makes the code easier to test and maintain.

**Step 2. Create a search method**

The search method should accept a query and return matching opening records.

Conceptually:

```
Future<List<FullOpening>> searchOpenings(
  String query,
);
```

Adapt the signature to the existing project conventions.

The search method should support:

- Opening-name searches.
- ECO-code searches.
- Case-insensitive matching.
- Partial matches.

Move-sequence search can be added if the initial implementation and database structure support it.

**Step 3. Handle empty searches**

The search method should not return every opening when the query is empty.

Instead, return an empty list or use a deliberate default browsing state.

**Step 4. Handle duplicate results**

Multiple records may share similar or identical names.

For example, two records could have the same opening name but different move sequences.

Do not automatically assume that opening names are unique.

A sensible initial policy is:

- Preserve distinct opening records.
- Distinguish them using ECO code and move sequence where appropriate.
- Avoid displaying identical records repeatedly.
- Keep track of the underlying record when a result is selected.

**Step 5. Test the search method**

Write tests for:

| Test                             | Expected behavior                         |
| -------------------------------- | ----------------------------------------- |
| Search an exact opening name     | Matching opening is returned              |
| Search part of a name            | Relevant matches are returned             |
| Search using lowercase letters   | Results are still found                   |
| Search using an ECO code         | Corresponding openings are returned       |
| Search for a nonexistent opening | Empty results                             |
| Search with an empty query       | No accidental full-database results       |
| Search duplicate names           | Distinct records are handled consistently |

**Deliverable:** A working search function that can retrieve opening records without depending on the user interface.

### **Phase 3: Build the hierarchical opening name tree**

Goal: Organize openings into expandable families and variations

This is one of the most important parts of issue #3004.

A flat search list is not enough. The website also allows users to browse opening names through a hierarchy.

**Step 1. Study the web implementation**

Read these files in Lila:

```
modules/opening/src/main/OpeningTree.scala

modules/opening/src/main/NameSection.scala
```

Focus on understanding:

- How opening names are divided into sections.
- How family names are identified.
- How variations are represented.
- How intermediate parent nodes are created.
- How an opening record is attached to its corresponding node.

You are reproducing the behavior in Dart, not copying the Scala implementation.

**Step 2. Define a tree-node model**

You need a data structure that represents an opening category and its children.

A simplified conceptual example:

```
class OpeningTreeNode {
  final String name;
  final List<OpeningTreeNode> children;
  final FullOpening? opening;

  OpeningTreeNode({
    required this.name,
    this.children = const [],
    this.opening,
  });
}
```

This is illustrative code. Adapt it to the project's conventions and decide whether immutable collections or separate category and opening models are more appropriate.

The important properties are:

- A node has a display name.
- A node can contain child nodes.
- A node can optionally represent an actual opening record.

Why is the `opening` field optional?

Because some nodes are just organizational categories.

For example, an intermediate node such as `Queen's Gambit` might organize several variations without necessarily representing the exact opening record selected by the user.

**Step 3. Split opening names into sections**

Consider an opening name such as:

```
Queen's Gambit Declined: Orthodox Defense
```

The tree-building algorithm needs to identify its sections.

Conceptually:

```
Queen's Gambit
    |
    Queen's Gambit Declined
        |
        Orthodox Defense
```

The actual splitting rules should follow the web implementation's `NameSection.scala` behavior.

Do not simply split every opening name on spaces. That would produce an incorrect hierarchy.

Pay attention to punctuation, colons, parentheses, and other naming conventions.

**Step 4. Build parent and child relationships**

For each opening:

1. Extract its name sections.
2. Start at the root of the tree.
3. Check whether the first section already exists.
4. If it does not exist, create it.
5. Move to the next section.
6. Repeat until all sections have been processed.
7. Attach the original opening record to the appropriate node.

A simplified example:

```
Input:
Queen's Gambit Declined: Orthodox Defense

Result:

Root
└── Queen's Gambit
    └── Queen's Gambit Declined
        └── Orthodox Defense
            └── Opening record
```

When another opening shares the same parent, it should be added under that existing parent rather than creating an entirely separate branch.

**Step 5. Establish a duplicate-name policy**

This deserves particular attention.

Suppose the database contains:

```
Opening A
ECO: D30
Moves: ...

Opening A
ECO: D31
Moves: ...
```

The tree should not accidentally overwrite one record with the other.

You should decide whether:

- Both records appear as separate selectable entries.
- They share a category but have separate leaf nodes.
- The UI displays their ECO codes to distinguish them.

The safest initial approach is to preserve distinct opening records and use a stable identifier based on the available record data.

**Step 6. Write unit tests for tree construction**

Test the following:

1. A single opening creates a valid tree.
2. Two openings with the same family share a parent.
3. Different families create separate parent nodes.
4. An opening with several variations creates the expected hierarchy.
5. Duplicate names do not overwrite one another.
6. Empty or unusual names do not crash the tree builder.
7. Opening records remain attached to the correct nodes.

**Deliverable:** A Dart function that accepts opening records and returns a hierarchical tree.

At this point, the tree should work without any Flutter UI.

### **Phase 4: Create the opening search screen**

Goal: Make the search and tree accessible to users

Now that the data and search logic work, create the interface.

Suggested new files:

```
lib/src/view/explorer/
    opening_search_screen.dart
    opening_search_widgets.dart
    opening_tree_widget.dart
```

These are proposed filenames. Check the repository's existing conventions before creating them.

**Step 1. Follow the existing screen conventions**

Review:

```
lib/src/view/user/search_screen.dart

lib/src/view/broadcast/broadcast_search_screen.dart
```

These provide examples of search interfaces already implemented in the mobile application.

Follow the repository's view rules:

- Use `PlatformScaffold`.
- Use `PlatformAppBar`.
- Use the established navigation helpers.
- Keep the screen structure stable while loading or displaying errors.
- Use Riverpod for asynchronous data and state management where appropriate.

Do not introduce a completely different UI architecture for this feature.

**Step 2. Add a search bar**

The screen needs a search field where users can enter:

```
Queen's Gambit Declined
```

The search field should:

- Accept text.
- Update the search query.
- Trigger the search function.
- Display matching results.
- Provide a way to clear the query.

Consider using a short debounce so the database is not queried unnecessarily for every keystroke.

**Step 3. Display search results**

Each result should communicate enough information for users to identify the opening.

A basic result row might display:

```
Queen's Gambit Declined

ECO: D30
```

Depending on available space, the result could also contain a small board preview.

Reuse existing components such as `SmallBoardPreview` rather than building another chessboard renderer.

**Step 4. Display the opening name tree**

When the user is browsing rather than searching, show the hierarchical catalogue.

For example:

```
Openings

▼ Queen's Gambit
    ▼ Queen's Gambit Declined
        Orthodox Defense
        Exchange Variation
    Queen's Gambit Accepted

▶ Sicilian Defense

▶ French Defense
```

Use Flutter's expandable list widgets or implement a custom recursive tree widget.

The widget should:

- Expand and collapse categories.
- Display child variations.
- Distinguish categories from selectable opening records.
- Allow users to select an individual opening.
- Avoid rendering the entire tree as one enormous flat list.

**Step 5. Handle loading, errors, and empty results**

The interface should have distinct states.

| State      | Expected UI                                      |
| ---------- | ------------------------------------------------ |
| Initial    | Show the opening catalogue or browsing tree      |
| Searching  | Display matching results                         |
| Loading    | Show a loading indicator                         |
| No results | Display a helpful message                        |
| Error      | Display an understandable error and retry option |

**Step 6. Add translations**

Any new user-facing strings must be added to:

```
translation/source/mobile.xml
```

Use the project's translation-generation script.
Do not manually edit generated ARB files.

**Deliverable:** A functional screen where users can search for openings and browse the opening hierarchy.

### **Phase 5: Connect opening selection to the chessboard**

Goal: Selecting an opening displays the correct chess position

This is where the new feature connects to the existing chess functionality.

The intended integration is:

**Opening search / name tree**

User selects an opening

**Opening record**

Name · ECO · UCI moves · FEN

**dartchess**

Parse and apply the opening moves

**Chess position / FEN**

Resulting position

**Existing mobile chessboard**

Display the selected opening

**Existing Opening Explorer**

Statistics and continuations for the selected position

**Step 1. Retrieve the selected opening record**

When the user taps an opening, retrieve the full record, not just its display name.

You will need its move sequence and other relevant metadata.

**Step 2. Process the moves using dartchess**

Inspect:

```
lib/src/model/common/chess.dart
```

Determine how the application currently parses FEN strings and represents chess moves.

Use the existing `dartchess` functionality to apply the opening's moves in order.

Conceptually:

```
Starting position
       |
       v
Apply move 1
       |
       v
Apply move 2
       |
       v
Apply move 3
       |
       v
Calculate resulting position
       |
       v
Generate FEN
```

The implementation must correctly handle invalid moves and malformed opening records.

Do not assume every database record is valid simply because it was loaded successfully.

**Step 3. Display the resulting position**

The strongest candidate for an interactive board is:

```
lib/src/view/analysis/game_analysis_board.dart
```

This component already works with the app's analysis functionality.

If you only need to display a static preview, use:

```
lib/src/widgets/board_preview.dart
```

or:

```
lib/src/widgets/board_thumbnail.dart
```

Choose the appropriate component based on the intended interaction.

**Step 4. Connect to the existing Opening Explorer**

Once the selected position is available as a FEN string, determine how to open or update the existing Opening Explorer.

The explorer already queries statistics using a chess position.

The goal is to reuse that functionality rather than create a second statistics implementation.

**Step 5. Preserve navigation state**

Ensure that the selected opening and its move sequence are preserved appropriately when navigating between the catalogue and explorer.

A user should not have to search for the opening again just because they navigated back to the previous screen.

**Deliverable:** Selecting an opening displays its correct position and allows the user to explore it using existing mobile functionality.

### **Phase 6: Add navigation and an entry point**

Goal: Make the new feature discoverable

The feature needs an entry point within the existing mobile application.

The issue specifically describes the opening catalogue as something that should eventually integrate with the existing Opening Explorer.&#x20;

[image](https://www.google.com/s2/favicons?domain=https://github.com\&sz=32)

GitHub



There are two reasonable approaches:

**Option A: Add an entry point inside the existing Opening Explorer**

For example:

```
Opening Explorer
    |
    ├── Search openings
    |
    └── Explore current position
```

This is probably the most natural starting point because users looking for opening information are already likely to visit this screen.

To implement navigation:

1. Find how the Opening Explorer screen is opened.
2. Inspect the existing route helpers.
3. Use `buildScreenRoute` to construct the new full-screen route.
4. Use `pushHidingTabBar` on the current tab navigator where appropriate.
5. Pass any necessary opening-selection information to the destination.
6. Test navigation forward and backward.

Do not introduce a new routing library or replace the application's existing navigation system.

### **Phase 7: Write automated tests**

Goal: Verify that the feature works and does not break existing functionality

Testing should happen throughout development, not just after the screen is finished.

The existing repository has several relevant tests:

```
test/model/explorer/opening_explorer_repository_test.dart

test/db/openings_database_test.dart

test/view/explorer/opening_explorer_screen_test.dart
```

These are good starting points.

You will likely need to introduce additional test files for the new functionality.

#### **7.1 Database and search tests**

Test:

- Searching by an exact opening name.
- Searching by part of an opening name.
- Searching with different capitalization.
- Searching by ECO code.
- Searching for a nonexistent opening.
- Searching with an empty query.
- Handling duplicate opening records.

#### **7.2 Tree-construction tests**

Test:

- A single opening.
- Multiple openings sharing the same family.
- Multiple variations under the same parent.
- Different opening families.
- Duplicate opening names.
- Unusual punctuation and naming conventions.
- Empty or malformed names.

#### **7.3 Chess-position tests**

Test:

- Loading a valid opening.
- Applying its UCI moves.
- Calculating the resulting FEN.
- Handling an invalid move.
- Handling an incomplete or malformed move sequence.
- Ensuring the resulting position matches the expected position.

One important detail: use known opening positions as test fixtures. Do not simply test that the generated FEN is nonempty.

#### **7.4 UI tests**

Test:

- The search screen loads.
- Search results appear.
- Clearing the search works.
- Empty results are handled.
- Tree categories expand.
- Tree categories collapse.
- Selecting an opening triggers the correct action.
- Loading and error states display correctly.

#### **7.5 Regression tests**

Finally, confirm that the existing Opening Explorer still works.

The new feature should not break:

- Existing FEN-based opening lookups.
- Opening statistics.
- Game continuations.
- Existing chessboard interactions.
- Analysis navigation.

### **Phase 8: Run the application and perform manual testing**

Automated tests are important, but this feature needs manual testing because it involves several connected interfaces.

Use the following checklist.

**Manual testing checklist**

0/13 completed

**Application launches**

The app builds and opens without errors.

**Opening catalogue**

The new catalogue can be accessed from the appropriate screen.

**Name search**

Searching for Queen's Gambit returns relevant results.

**ECO search**

Searching for an ECO code returns relevant openings.

**Partial search**

Partial names return relevant matches.

**Opening tree**

Opening families and variations are organized correctly.

**Expandable categories**

Users can expand and collapse tree categories.

**Opening selection**

Selecting an opening displays the correct chess position.

**Move processing**

The selected opening's moves are applied correctly.

**Opening Explorer**

The selected position can be explored using existing functionality.

**Navigation**

Users can navigate backward without losing necessary state.

**Offline behavior**

Local catalogue search works without an internet connection.

**Existing functionality**

The original Opening Explorer continues to work.

Reset checklist

## **5. Recommended code organization**

The following is a proposed structure for the feature. It is not intended to replace existing project architecture.

```
lib/src/
│
├── db/
│   └── openings_database.dart
│
├── service/
│   └── opening_service.dart
│
├── model/
│   └── explorer/
│       ├── opening_explorer.dart
│       ├── opening_explorer_repository.dart
│       │
│       ├── opening_catalogue.dart          NEW
│       ├── opening_tree_node.dart          NEW
│       └── opening_catalogue_repository.dart NEW
│
├── view/
│   └── explorer/
│       ├── opening_explorer_screen.dart
│       ├── opening_explorer_view.dart
│       ├── opening_search_screen.dart      NEW
│       ├── opening_search_widgets.dart     NEW
│       └── opening_tree_widget.dart        NEW
│
└── model/common/
    └── chess.dart
```

The exact placement of the new classes should follow the repository's existing conventions. For example, if there is already an established location for Riverpod providers, put the new providers there instead of creating an unrelated architecture.

### **What each new component should do**

| Component                           | Responsibility                                                 |
| ----------------------------------- | -------------------------------------------------------------- |
| `opening_catalogue.dart`            | Represents catalogue information if a separate model is needed |
| `opening_tree_node.dart`            | Represents parent and child relationships                      |
| `opening_catalogue_repository.dart` | Retrieves and searches opening records                         |
| `opening_search_screen.dart`        | Main search and browsing interface                             |
| `opening_search_widgets.dart`       | Search input and result presentation                           |
| `opening_tree_widget.dart`          | Displays the expandable hierarchy                              |

Clarifying Answers: 
1) The requested deliverable is search plus tree browsing and an interactive opening board.
2) Eco and move/uci search is required 
3) Approximate parity is acceptable. Broadly comparable search and browsing using the mobile dataset is the goal.  Turn the website ranking rules into explicit expected behavior. If parity is not possible, explain possible choices to me and ask what should be done, do not make assumptions 
4) When the user is already in analysis mode, use current mobile processes to give user options. Allow users to search new moves and reset selection behavior. 
5) Use the website's logic for handling duplicate identities. 
6) A mobile node must support both being selectable and expandable. 
7) Use website’s logic for handling search edge cases 
    A maximum of 32 results.
    A 200-character input limit and at most six search tokens.
    Unicode accent normalization.
    Removal of non-alphanumeric token characters.
    defence → defense normalization.
    Exclusion of the generic terms opening and variation.
    Direct prefix matching against name, PGN, numbered PGN, and UCI.
    Separate token scoring for exact, prefix, and substring matches, plus a key-length penalty.
    A ranking/tie behavior that the prompt does not define.
8) Do NOT make assumptions, always ask for clarity.

## **6. What should NOT be built?**

It is just as important to understand what is outside the scope of this bug.

| Do not build                                       | Reason                                                             |
| -------------------------------------------------- | ------------------------------------------------------------------ |
| A new chess engine                                 | `dartchess` already handles chess rules                            |
| A new chessboard renderer                          | Existing board components can be reused                            |
| A new statistics API                               | The existing Opening Explorer already handles statistics           |
| A completely separate opening database immediately | Validate the existing SQLite database first                        |
| A new backend API immediately                      | Start with local catalogue functionality                           |
| A direct Scala-to-Dart translation                 | Reproduce the algorithms, not the language-specific implementation |
| A second navigation system                         | Follow existing Flutter navigation conventions                     |
| A duplicate Opening Explorer                       | Integrate with the existing one                                    |


The main objective is to connect existing functionality rather than duplicate it.

The following is a proposed acceptance checklist based on the issue and the technical investigation.

**Core functionality**

- Users can search for openings by name.
- Users can search for openings by ECO code.
- Search results display the opening name and relevant identifying information.
- Users can browse an opening-name hierarchy.
- Opening categories can expand and collapse.
- Selecting an opening loads its corresponding chess position.
- The existing mobile chessboard displays that position.
- The selected position can be explored using existing Opening Explorer functionality.

**Technical requirements**

- Existing SQLite infrastructure is reused where appropriate.
- Search and tree construction are separated from UI code.
- `dartchess` handles move processing.
- Duplicate opening records are handled correctly.
- Database completeness has been investigated.
- Existing navigation conventions are followed.
- New functionality has automated tests.
- Existing Opening Explorer functionality is not broken.

**Quality requirements**

- Search handles empty and unsuccessful queries.
- Invalid opening records do not crash the application.
- Loading and error states are handled.
- New UI strings support the translation system.
- The feature is manually tested on a simulator.