# frozen_string_literal: true

module Katalyst
  module Tables
    module Cells
      # Formats the value as a datetime
      # @param format [Symbol, String] an I18n time format name or a format string
      # @param relative [Boolean] if true, show today's timestamps as relative times
      class TimeComponent < CellComponent
        include ActionView::Helpers::DateHelper

        def initialize(format:, relative:, **)
          super(**)

          @format   = format
          @relative = relative
        end

        def value
          super&.to_time
        end

        def rendered_value
          @relative ? relative_time : absolute_time
        end

        private

        def default_html_attributes
          {
            data:  { cell_type: "datetime" },
            title: (absolute_time if row.body? && @relative && today?),
          }
        end

        def absolute_time
          value.present? ? I18n.l(value, format: @format) : ""
        end

        def today?
          value&.to_date == Date.current
        end

        def relative_time
          return "" if value.blank?

          if today?
            if value > Time.current
              "#{distance_of_time_in_words(value, Time.current)} from now".capitalize
            else
              "#{distance_of_time_in_words(value, Time.current)} ago".capitalize
            end
          else
            absolute_time
          end
        end
      end
    end
  end
end
