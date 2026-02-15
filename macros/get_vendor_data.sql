{% macro get_vendor_data(vendor_id) %}
  case {{ vendor_id }}
    {% for cifra, ime in {1: 'Creative Mobile Technologies', 2: 'VeriFone Inc.', 4: 'Unknown/Other'}.items() %}
      when {{ cifra }} then '{{ ime }}'
    {% endfor %}
    else 'Unknown'
  end
{% endmacro %}
