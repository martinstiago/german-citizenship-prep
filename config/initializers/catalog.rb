# Provenance of the mirrored BAMF catalogue (source_url, stand, retrieved_on), shown in the footer.
CATALOG_META = YAML.load_file(Rails.root.join("db/seeds/catalog.yml")).freeze
