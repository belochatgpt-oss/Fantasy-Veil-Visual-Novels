extends RefCounted

# These are clearly marked studio placeholders, not established Fantasy Veil canon.
static func stories(shelf: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if shelf == "official":
		result = [
			{
				"id": "sample_unwritten_skies",
				"title": "The Cartographer of Unwritten Skies",
				"category": "MAIN STORY • STUDIO SAMPLE",
				"genre": "Fantasy · Mystery",
				"chapters": 8,
				"author": "Fantasy Veil Studio",
				"synopsis": "A mapmaker discovers a constellation that appears only on maps drawn by people who have lost something important.",
				"preview": "The first star appeared where the ink should have dried. It did not shine like the others; it moved, slowly, as though the night itself were turning a page. By dawn, the map had gained a road no traveler remembered drawing.",
				"accent": "#b89a69"
			},
			{
				"id": "sample_kingdom_rain",
				"title": "A Kingdom Behind the Rain",
				"category": "SIDE STORY • STUDIO SAMPLE",
				"genre": "Fantasy · Adventure",
				"chapters": 5,
				"author": "Fantasy Veil Studio",
				"synopsis": "A courier follows a silver river through a storm and finds a city that has been waiting for a message for a hundred years.",
				"preview": "Rain fell upward beyond the old bridge. The courier stopped, checked the sealed letter, and looked again. Somewhere inside the storm, bells began to answer one another.",
				"accent": "#779bb0"
			},
			{
				"id": "sample_last_lantern",
				"title": "The Last Lantern Keeper",
				"category": "SHORT TALE • STUDIO SAMPLE",
				"genre": "Wonder · Character",
				"chapters": 3,
				"author": "Fantasy Veil Studio",
				"synopsis": "At the edge of a sleeping harbor, one keeper tends a light that guides memories home.",
				"preview": "Every evening, the lantern keeper lit the flame before the first boat appeared. No one knew who had built the lighthouse, but everyone knew the harbor felt smaller when its light went dark.",
				"accent": "#a98cb8"
			}
		]
	else:
		result = [
			{
				"id": "community_demo_01",
				"title": "The Clockwork Orchard",
				"category": "COMMUNITY PREVIEW",
				"genre": "Whimsical · Adventure",
				"chapters": 4,
				"author": "Example Creator",
				"synopsis": "An apprentice gardener inherits an orchard where every tree grows a different hour of the day.",
				"preview": "At noon, the oldest tree dropped a small brass fruit. It rolled uphill, stopped at the gardener's boot, and began to tick.",
				"accent": "#9caa83"
			},
			{
				"id": "community_demo_02",
				"title": "Letters from the Deep Blue",
				"category": "COMMUNITY PREVIEW",
				"genre": "Mystery · Journey",
				"chapters": 6,
				"author": "Example Creator",
				"synopsis": "A lighthouse receives letters from a shore that vanished from every map.",
				"preview": "The envelope was dry, although it had arrived beneath the tide. The handwriting belonged to someone who had been missing for thirty years.",
				"accent": "#6f9fae"
			}
		]
	return result
