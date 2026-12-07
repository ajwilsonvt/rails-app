// Shows the argument field only for operations that take one.
$(document).on('turbolinks:load', function () {
  var $operation = $('.js-operation');
  if (!$operation.length) { return; }

  function sync() {
    var kind = $operation.find('option:selected').data('argument');
    $('.js-argument').toggle(kind !== 'none');
    $('#argument').attr('type', kind === 'count' ? 'number' : 'text');
  }

  $operation.on('change', sync);
  sync();
});
