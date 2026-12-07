# The texts people type are theirs, so they stay out of the logs.
Rails.application.config.filter_parameters += %i[input pipeline argument title]
