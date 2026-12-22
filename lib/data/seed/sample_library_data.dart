/// Sample library content used only by the debug seeder.
///
/// This is the former `assets/dummy/*.json` data. Each record stores
/// `ageMinutes`: minutes before the seeding time, chosen so the formatted
/// relative labels match the B5 screenshots.
library;

const String kSampleTagsJson = r'''
[
{"id":"tag-finance","name":"Finance","ageMinutes":600},
{"id":"tag-learning","name":"Learning","ageMinutes":540},
{"id":"tag-reading","name":"Reading","ageMinutes":480},
{"id":"tag-design","name":"Design","ageMinutes":420},
{"id":"tag-tokens","name":"Tokens","ageMinutes":360},
{"id":"tag-flutter","name":"Flutter","ageMinutes":300},
{"id":"tag-productivity","name":"Productivity","ageMinutes":240},
{"id":"tag-architecture","name":"Architecture","ageMinutes":180},
{"id":"tag-video","name":"Video","ageMinutes":120},
{"id":"tag-career","name":"Career","ageMinutes":60}
]
''';

const String kSampleCollectionsJson = r'''
[
{"id":"col-reading-list","name":"Reading List","iconKey":"auto_stories","description":"Articles and useful reads.","ageMinutes":120},
{"id":"col-inspiration","name":"Inspiration","iconKey":"palette","description":"Ideas and creative references.","ageMinutes":1560},
{"id":"col-work-resources","name":"Work Resources","iconKey":"work","description":"Useful tools and materials.","ageMinutes":3000},
{"id":"col-watch-later","name":"Watch Later","iconKey":"smart_display","description":"Videos worth watching.","ageMinutes":4440},
{"id":"col-design-systems","name":"Design Systems","iconKey":"folder","description":"Tokens, component specs, and pattern explorations.","ageMinutes":5880},
{"id":"col-personal-notes","name":"Personal Notes","iconKey":"edit_note","description":"Thoughts and saved memos.","ageMinutes":7320},
{"id":"col-recipe-box","name":"Recipe Box","iconKey":"star","description":"Things to cook on a slow Sunday.","ageMinutes":10080},
{"id":"col-flutter-notes","name":"Flutter Notes","iconKey":"collections_bookmark","description":"Widget patterns and API notes worth keeping.","ageMinutes":20160}
]
''';

const String kSampleItemsJson = r'''
[
{"id":"item-01","type":"social","title":"Minimal Workspace Inspiration","url":"https://social.example.com/minimal-workspace-thread","source":"Social Content","description":"A thread of quiet desks, warm wood and one plant per room.","collectionId":"col-inspiration","tagIds":["tag-design","tag-productivity"],"isFavorite":true,"thumbnailKey":"social","ageMinutes":120},
{"id":"item-02","type":"article","title":"Complete Guide to Personal Finance","url":"https://example.com/personal-finance","source":"Example Finance Website","description":"Explore practical financial planning, budgeting and money management strategies in one comprehensive guide.","collectionId":"col-reading-list","tagIds":["tag-finance","tag-learning","tag-reading"],"isFavorite":true,"thumbnailKey":"article","ageMinutes":1560},
{"id":"item-03","type":"website","title":"Useful Design Resources","url":"https://designresources.example.com","source":"Design Resources","description":"A hand-checked directory of type foundries, palettes and icon sets.","collectionId":"col-inspiration","tagIds":["tag-design"],"isFavorite":false,"thumbnailKey":"website","ageMinutes":2940},
{"id":"item-04","type":"image","title":"Beautiful Architecture Collection","url":"https://images.example.com/architecture-collection","source":"Image Collection","description":"Concrete, glass and a lot of afternoon light.","collectionId":"col-inspiration","tagIds":["tag-architecture","tag-design"],"isFavorite":false,"thumbnailKey":"image","ageMinutes":4380},
{"id":"item-05","type":"video","title":"Flutter Development Tutorial","url":"https://video.example.com/flutter-slivers","source":"Video Content","description":"Building a scrollable layout with slivers, step by step.","collectionId":"col-watch-later","tagIds":["tag-flutter","tag-video"],"isFavorite":true,"thumbnailKey":"video","ageMinutes":5820},
{"id":"item-06","type":"note","title":"Ideas for My Next Project","url":null,"source":"Personal Note","description":"A pocket library for everything I save and never re-read.","collectionId":"col-design-systems","tagIds":["tag-productivity"],"isFavorite":false,"thumbnailKey":"note","ageMinutes":7260},
{"id":"item-07","type":"article","title":"How to Build Better Reading Habits","url":"https://learning.example.com/reading-habits","source":"Learning Resources","description":"Small, repeatable routines that survive a busy week.","collectionId":"col-reading-list","tagIds":["tag-reading","tag-learning"],"isFavorite":false,"thumbnailKey":"article","ageMinutes":3060},
{"id":"item-08","type":"article","title":"Useful Productivity Techniques","url":"https://example.com/productivity-techniques","source":"Online Article","description":"Timeboxing, the two-minute rule and why both fail without a weekly review.","collectionId":"col-reading-list","tagIds":["tag-productivity"],"isFavorite":false,"thumbnailKey":"article","ageMinutes":4500},
{"id":"item-09","type":"social","title":"Interesting Books for Personal Growth","url":"https://social.example.com/book-thread","source":"Social Content","description":"Twelve recommendations from a thread that stayed useful.","collectionId":"col-reading-list","tagIds":["tag-reading"],"isFavorite":false,"thumbnailKey":"social","ageMinutes":5940},
{"id":"item-10","type":"video","title":"Learning New Skills Effectively","url":"https://video.example.com/learning-skills","source":"Video Content","description":"Deliberate practice, explained without the motivational filler.","collectionId":"col-watch-later","tagIds":["tag-learning","tag-video"],"isFavorite":false,"thumbnailKey":"video","ageMinutes":7380},
{"id":"item-11","type":"note","title":"My Reading Notes","url":null,"source":"Personal Note","description":"Chapter notes on attention, and the pages I want to re-read in spring.","collectionId":"col-reading-list","tagIds":["tag-reading","tag-learning"],"isFavorite":false,"thumbnailKey":"note","ageMinutes":8700},
{"id":"item-12","type":"website","title":"Best Websites for Creative Design Resources","url":"https://designresources.example.com/creative","source":"designresources.example.com","description":"Thirty sites, sorted by what they are actually good for.","collectionId":"col-inspiration","tagIds":["tag-design"],"isFavorite":false,"thumbnailKey":"website","ageMinutes":10140},
{"id":"item-13","type":"article","title":"Modern Interior Design Ideas","url":"https://designmag.example.com/interiors","source":"Design Magazine","description":"Warm minimalism without the showroom emptiness.","collectionId":null,"tagIds":["tag-design"],"isFavorite":false,"thumbnailKey":"article","ageMinutes":10260},
{"id":"item-14","type":"video","title":"Creative UI Design Inspiration","url":"https://video.example.com/ui-inspiration","source":"Video Content","description":"A walkthrough of motion details that make an interface feel finished.","collectionId":"col-watch-later","tagIds":["tag-design","tag-video"],"isFavorite":false,"thumbnailKey":"video","ageMinutes":10380},
{"id":"item-15","type":"image","title":"Beautiful Minimalist Photography","url":"https://images.example.com/minimalist-photography","source":"Image Collection","description":"Negative space, soft grain, one subject per frame.","collectionId":"col-inspiration","tagIds":["tag-design"],"isFavorite":false,"thumbnailKey":"image","ageMinutes":10500},
{"id":"item-16","type":"note","title":"Ideas for My Next Design Project","url":null,"source":"Personal Note","description":"A token editor, a reading tracker, and something about paper.","collectionId":"col-design-systems","tagIds":["tag-design","tag-tokens"],"isFavorite":false,"thumbnailKey":"note","ageMinutes":10620},
{"id":"item-17","type":"website","title":"Color Tokens & Semantic Palettes","url":"https://designsystems.io/foundations","source":"Design Systems","description":"Practical architecture for multi-theme digital utilities.","collectionId":"col-design-systems","tagIds":["tag-design","tag-tokens"],"isFavorite":false,"thumbnailKey":"website","ageMinutes":20220},
{"id":"item-18","type":"article","title":"A Practical Guide to Offline-First Mobile Architecture","url":"https://engineering.example.com/offline-first","source":"Engineering Notes","description":"Local-first storage, conflict handling and why the network should be an optimisation, never a requirement.","collectionId":"col-work-resources","tagIds":["tag-architecture","tag-learning"],"isFavorite":false,"thumbnailKey":"article","ageMinutes":20340},
{"id":"item-19","type":"custom","title":"Sourdough starter schedule","url":null,"source":"Custom","description":"Feed at 8am and 8pm, bake on Sunday morning.","collectionId":"col-recipe-box","tagIds":[],"isFavorite":false,"thumbnailKey":"custom","ageMinutes":30300},
{"id":"item-20","type":"website","title":"Material 3 component gallery and specification reference","url":"https://m3.material.io/components","source":"m3.material.io","description":"A very long title on purpose: it must ellipsize to a single line in the saved row and to two lines on the details card without overflowing its container.","collectionId":"col-work-resources","tagIds":["tag-design","tag-tokens"],"isFavorite":false,"thumbnailKey":"website","ageMinutes":30420},
{"id":"item-21","type":"note","title":"Questions for the next 1:1","url":null,"source":"Personal Note","description":"Scope, ownership, and what good looks like in six months.","collectionId":"col-work-resources","tagIds":["tag-career"],"isFavorite":false,"thumbnailKey":"note","ageMinutes":30540},
{"id":"item-22","type":"social","title":"One-page weekly review template","url":"https://social.example.com/weekly-review","source":"Social Content","description":"Five prompts, ten minutes, every Friday afternoon.","collectionId":null,"tagIds":[],"isFavorite":false,"thumbnailKey":"social","ageMinutes":43200},
{"id":"item-23","type":"article","title":"Deep Work Strategies for Builders","url":"https://focusjournal.example.com/deep-work","source":"Focus Journal","description":"Protecting uninterrupted blocks of time in a noisy calendar.","collectionId":"col-reading-list","tagIds":["tag-productivity","tag-reading"],"isFavorite":false,"thumbnailKey":"article","ageMinutes":10740},
{"id":"item-24","type":"website","title":"Typography Handbook for Digital Reading","url":"https://typehandbook.example.com","source":"typehandbook.example.com","description":"Line length, contrast, and optical sizing for long-form essays.","collectionId":"col-reading-list","tagIds":["tag-design","tag-reading"],"isFavorite":true,"thumbnailKey":"website","ageMinutes":20460},
{"id":"item-25","type":"article","title":"How Evergreen Notes Compound Over Time","url":"https://craft.example.com/evergreen-notes","source":"Knowledge Craft","description":"Writing atomic notes that stay useful years after you save them.","collectionId":"col-reading-list","tagIds":["tag-learning","tag-reading"],"isFavorite":false,"thumbnailKey":"article","ageMinutes":20580},
{"id":"item-26","type":"image","title":"Annotated Library Shelf Diagrams","url":"https://images.example.com/library-shelf-diagrams","source":"Image Collection","description":"Visual taxonomy sketches for personal digital archives.","collectionId":"col-reading-list","tagIds":["tag-architecture","tag-reading"],"isFavorite":false,"thumbnailKey":"image","ageMinutes":30660},
{"id":"item-27","type":"custom","title":"Quarterly Reading Goal Checklist","url":null,"source":"Custom","description":"Twelve non-fiction books and twenty essays across the year.","collectionId":"col-reading-list","tagIds":["tag-reading"],"isFavorite":false,"thumbnailKey":"custom","ageMinutes":30780},
{"id":"item-28","type":"note","title":"Book Club Discussion Questions","url":null,"source":"Personal Note","description":"Key chapters and quotes to bring up at the Friday meetup.","collectionId":"col-reading-list","tagIds":["tag-reading","tag-learning"],"isFavorite":false,"thumbnailKey":"note","ageMinutes":43320},
{"id":"item-29","type":"article","title":"Comprehensive Architecture Guide for Offline-First Personal Knowledge Management and Local Storage","url":"https://systemsq.example.com/offline-knowledge-architecture-and-durable-local-storage","source":"Systems Quarterly","description":"A long-form reference covering local indexes, deterministic sync, and durable file formats for private libraries.","collectionId":"col-reading-list","tagIds":["tag-architecture","tag-learning","tag-reading"],"isFavorite":true,"thumbnailKey":"article","ageMinutes":43440},
{"id":"item-30","type":"note","title":"Quiet Weekend Reading List Ideas","url":null,"source":"Personal Note","description":"Short essays, design histories, and architecture monographs.","collectionId":"col-personal-notes","tagIds":["tag-reading"],"isFavorite":false,"thumbnailKey":"note","ageMinutes":7500}
]
''';
