
{}
  :about "|Machine-generated snapshot. Do not edit directly — changes will be overwritten. Use `calcit query` to inspect and `calcit edit`/`calcit tree` to modify. Run `calcit docs agents --contract` before mutations; use `--full` for first orientation or changed contract digest. Manual edits must follow format and schema conventions, then run `calcit edit format`."
  :package |app
  :entries $ {} $ :default
    {} (:description |) (:init-fn 'app.main/main!) (:mode :js) (:reload-fn 'app.main/reload!) (:target :browser)
      :feature-policy $ {}
      :modules $ [] |respo.calcit/ |respo-ui.calcit/ |reel.calcit/ |alerts.calcit/ |js-ffi/ |respo-feather.calcit/
      :type-slots $ {} $ :dispatch-op 'app.schema/Op
  :files $ {}
    'app.comp.barcode $ %{} 'FileEntry
      :defs $ {}
        'MenuOptionValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion MenuOptionValue String (Map Tag Number) (List respo-alerts.schema/MenuItem)
            Fn (JsNullish respo-alerts.schema/MenuItem)
              Fn app.schema/Op $ -> Unit
              -> Unit
          :examples $ []
          :schema $ quote UnionDef
        'barcodes-list $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def barcodes-list
            [] (app.schema/BarcodeFormat :code-128) (app.schema/BarcodeFormat :gs1-128)
          :examples $ []
          :schema $ quote $ List app.schema/BarcodeFormat
        'comp-barcode $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-barcode (states code code-data)
            let
                menu-options $ ->
                  assert-type ({}) (Map Tag MenuOptionValue)
                  assoc :title |Demo
                  assoc :style $ {} $ :width 300
                  assoc :backdrop-style $ assert-type ({}) (Map Tag Number)
                  assoc :items $ .map barcodes-list $ fn (format)
                    match format
                      (:code-128) (respo-alerts.schema/MenuItem :item :code-128 |CODE128)
                      (:gs1-128) (respo-alerts.schema/MenuItem :item :gs1-128 |GS1-128)
                  assoc :on-result $ fn (result d!)
                    fn-type $ Fn (JsNullish respo-alerts.schema/MenuItem)
                      Fn app.schema/Op $ -> Unit
                      -> Unit
                    match (js-nullish->option result)
                      (:some item)
                        match item $
                          :item selected _
                          d! $ app.schema/Op :code-format (code-data :id) (app.schema/decode-barcode-format selected)
                      (:none) &unit
                    , &unit
                code-menu-plugin $ use-modal-menu-with (>> states :codes) menu-options app.schema/plugin-state-op
              []
                effect-render-code code $ code-data :format
                div
                  {} $ :style ui/center
                  div ({})
                    img $ {}
                  .render code-menu-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States String app.schema/CodeView (-> respo.schema/Component) (:features :js-ffi)
        'effect-render-code $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-render-code (code format) (action el)
            when
              or (= action :mount) (= action :update)
              match
                browser/element-query-selector (browser/element-host el) |img
                (:none) &unit
                (:some image)
                  match
                    try-js $ let
                        render-barcode! $ js-cast jsbarcode $ Fn js-ffi.browser/DomElementHost String JsObject (-> Unit)
                        opts $ match format
                          (:gs1-128)
                            js-object (:displayValue false) (:format |CODE128) (:ean128 true)
                          (:code-128)
                            js-object (:displayValue false) (:format |CODE128)
                      render-barcode! image code opts
                    (:ok _) &unit
                    (:err error)
                      do (js/console.error error) (browser/element-set-attribute! image |src |) (browser/element-set-attribute! image |alt |Failed-to-render)
            , &unit
          :examples $ []
          :schema $ quote $ Fn String app.schema/BarcodeFormat (-> respo.schema/Effect) (:features :js-ffi)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.barcode
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp defeffect >> <> div button textarea span input img
            respo.comp.space :refer $ =<
            reel.comp.reel :refer $ comp-reel
            app.config :refer $ dev?
            |qrcode :as qrcode
            |jsbarcode :default jsbarcode
            respo-alerts.core :refer $ use-modal-menu-with
            js-ffi.browser :as browser
    'app.comp.container $ %{} 'FileEntry
      :defs $ {}
        'comp-container $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-container (reel on-control)
            let
                store $ :store reel
                states $ decode-map-as
                  .unwrap $ get store :states
                  Map Tag schema/StateValue
                remove-plugin $ use-confirm-with (>> states :remove)
                  {} $ :text "|Are use sure to remove?"
                  , app.schema/plugin-state-op
                create-plugin $ use-prompt-with (>> states :create)
                  {}
                    :input-style $ {} $ :font-family ui/font-code
                    :text "|Add new code"
                    :button-text |Render
                  , app.schema/plugin-state-op
              [] (effect-layout)
                div
                  {} $ :style $ merge ui/global ui/fullscreen ui/column
                  if
                    match (get store :pointer)
                      (:some pointer)
                        match pointer
                          (String _) true
                          _ false
                      (:none) false
                    div
                      {} $ :style $ merge ui/expand ui/column
                      div
                        {} $ :style $ merge ui/row-parted
                          {} $ :padding 8
                        span $ {}
                        comp-icon |arrow-up
                          {} (:font-size 20)
                            :color $ hsl 200 80 80
                            :cursor :pointer
                          fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn schema/Op (-> Unit) (:features :io :state)
                              -> Unit
                              :features :io :state
                            d! $ schema/Op :touch-code $ decode-map-as
                              .unwrap-or (get store :pointer) |
                              , String
                            scroll-first!
                            , &unit
                      let
                          code-data $ app.schema/read-code-view $ .unwrap-or
                            get (app.schema/read-codes store)
                              decode-map-as
                                .unwrap-or (get store :pointer) |
                                , String
                            assert-type ({}) (Map Tag schema/StateValue)
                          code $ code-data :code
                        div
                          {} $ :style $ merge ui/expand ui/center
                          div
                            {} $ :style ui/row-middle
                            <> code $ {} (:font-size 20) (:font-family ui/font-code)
                            space-x 8
                            comp-icon |toggle-right
                              {} (:size 20)
                                :color $ hsl 0 0 80
                                :font-size 20
                                :cursor :pointer
                              fn (e d!)
                                fn-type $ Fn respo.schema/RespoEvent
                                  Fn schema/Op (-> Unit) (:features :io :state)
                                  -> Unit
                                  :features :io :state
                                d! $ schema/Op :toggle-barcode $ code-data :id
                                , &unit
                          if (code-data :barcode?)
                            comp-barcode (>> states :barcode) code code-data
                            comp-qrcode code
                          comp-note (>> states :note) code-data
                      div
                        {} $ :style $ merge ui/row-parted
                          {} $ :padding 16
                        span $ {}
                        span
                          {} $ :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn schema/Op $ -> Unit
                              -> Unit
                            .show remove-plugin d! $ fn ()
                              d! $ schema/Op :remove-code $ decode-map-as
                                .unwrap-or (get store :pointer) |
                                , String
                              match
                                first $ .to-list $ keys
                                  let
                                      codes $ schema/read-codes store
                                      pointer $ .unwrap-or (get store :pointer) |
                                    match (try-decode-map-as pointer String)
                                      (:ok ptr) (.dissoc codes ptr)
                                      (:err _) codes
                                (:some id)
                                  d! $ schema/Op :pointer id
                                (:none) &unit
                            , &unit
                          comp-i |x-circle 20 $ hsl 0 80 70
                    div
                      {} $ :style $ merge ui/expand ui/center
                        {} (:font-family ui/font-fancy) (:font-size 24)
                          :color $ hsl 0 0 80
                      <> "|No selection"
                  comp-sidebar store
                  div
                    {} $ :style $ merge ui/center
                      {} (:padding 16) (:margin :auto)
                    span
                      {}
                        :style $ {} $ :cursor :pointer
                        :on-click $ fn (e d!)
                          fn-type $ Fn respo.schema/RespoEvent
                            Fn schema/Op $ -> Unit
                            -> Unit
                          .show create-plugin d! $ fn (result)
                            fn-type $ Fn String $ -> Unit
                            when-not (blank? result)
                              d! $ schema/Op :add-code result
                            , &unit
                          , &unit
                      comp-i |plus-square 28 $ hsl 200 80 80
                  .render remove-plugin
                  .render create-plugin
                  if dev?
                    Some $ comp-typed-reel (>> states :reel) reel ({}) on-control
                    , None
                  if dev?
                    Some $ comp-inspect |store store $ {} (:bottom 0)
                    , None
          :examples $ []
          :schema $ quote $ Fn
            reel.typed/State schema/Op $ Map Tag schema/StateValue
            Fn reel.typed/Control (-> Unit) (:features :io :state)
            -> respo.schema/Component
            :features :io :js-ffi :state
        'comp-note $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-note (states code)
            let
                note-plugin $ use-prompt-with (>> states :create)
                  {} (:text "|Some note:") (:button-text |Add)
                    :initial $ .unwrap-or (code :note) |
                  , app.schema/plugin-state-op
              div
                {} $ :style ui/row-middle
                <>
                  .unwrap-or (code :note) |...
                  {} $ :color $ hsl 0 0 70
                space-x 8
                span
                  {}
                    :style $ {} $ :cursor :pointer
                    :on-click $ fn (e d!)
                      fn-type $ Fn respo.schema/RespoEvent
                        Fn schema/Op $ -> Unit
                        -> Unit
                      .show note-plugin d! $ fn (result)
                        fn-type $ Fn String $ -> Unit
                        let
                            id $ code :id
                          d! $ schema/Op :note-code id $ if (blank? result) None (Some result)
                      , &unit
                  comp-i |edit 14 $ hsl 0 0 80
                .render note-plugin
          :examples $ []
          :schema $ quote $ Fn respo.schema/States schema/CodeView (-> respo.schema/Component) (:features :io :js-ffi :state)
        'comp-sidebar $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-sidebar (store)
            div
              {} $ :style $ merge ui/expand
                {}
                  :background-color $ hsl 0 0 96
                  :display :flex
                  :padding "|10px 60px"
              list->
                {}
                  :style $ merge $ {} (:margin :auto) (:white-space :nowrap)
                  :class-name |scroll-area
                -> (schema/read-codes store) distinct-values .to-list (.map schema/read-code-view)
                  .sort-by $ fn (code)
                    - 0 $ code :time
                  .map $ fn (code)
                    [] (code :id)
                      div
                        {}
                          :style $ if
                            &= (code :id)
                              .unwrap-or (get store :pointer) |
                            assoc style-card :background-color :white
                            , style-card
                          :on-click $ fn (e d!)
                            fn-type $ Fn respo.schema/RespoEvent
                              Fn schema/Op $ -> Unit
                              -> Unit
                            d! $ schema/Op :pointer $ code :id
                            , &unit
                        div ({})
                          <> (code :code)
                            {} (:font-size 16) (:line-height |40px) (:display :inline-block)
                        div ({})
                          <>
                            .unwrap-or (code :note) |
                            {}
                              :color $ hsl 0 0 80
                              :font-family ui/font-normal
                              :font-size 12
                        div ({})
                          if (code :barcode?)
                            Some $ comp-i |bar-chart 16 $ hsl 0 0 0
                            , None
          :examples $ []
          :schema $ quote $ Fn (Map Tag schema/StateValue) (-> respo.schema/Component) (:features :js-ffi)
        'effect-layout $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-layout () (action el) &unit
          :examples $ []
          :schema $ quote $ Fn (-> respo.schema/Effect) (:features :js-ffi)
        'scroll-first! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn scroll-first! ()
            match (browser/query-selector |.scroll-area>:first-child)
              (:some element)
                .!scrollIntoView element $ js-object (:behavior |smooth) (:block |nearest) (:inline |nearest)
              (:none) &unit
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi)
        'style-card $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def style-card
            {} (:padding "|12px 12px") (:font-size 18) (:font-family ui/font-code) (:cursor :pointer)
              :border-bottom $ str "|1px solid " $ hsl 0 0 88
              :text-overflow :ellipsis
              :overflow :hidden
              :min-width 60
              :height 120
              :display :inline-block
          :examples $ []
          :schema $ quote $ Map Tag respo-ui.schema/StyleValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.container
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp defeffect >> list-> <> div button textarea span input
            respo.comp.space :refer $ space-x
            respo.comp.inspect :refer $ comp-inspect
            reel.comp.reel :refer $ comp-typed-reel
            app.config :refer $ dev?
            app.comp.qrcode :refer $ comp-qrcode
            app.comp.barcode :refer $ comp-barcode
            |qrcode :as qrcode
            feather.core :refer $ comp-icon comp-i
            respo-alerts.core :refer $ use-prompt-with use-confirm-with
            js-ffi.browser :as browser
            app.schema :as schema
    'app.comp.qrcode $ %{} 'FileEntry
      :defs $ {}
        'comp-qrcode $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defcomp comp-qrcode (code)
            [] (effect-render-code code)
              div ({})
                img $ {}
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Component) (:features :io :js-ffi :state)
        'effect-render-code $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defeffect effect-render-code (code) (action el)
            when
              or (= action :mount) (= action :update)
              match
                browser/element-query-selector (browser/element-host el) |img
                (:none) &unit
                (:some image)
                  let
                      promise $ contract/expect-object |qrcode-promise $ qrcode/toDataURL code
                    shared/promise-observe! promise
                      fn (url)
                        browser/element-set-attribute! image |src $ contract/expect-string |qrcode-url url
                      fn (error) (js/console.error error) (browser/element-set-attribute! image |alt |Failed-to-render)
            , &unit
          :examples $ []
          :schema $ quote $ Fn String (-> respo.schema/Effect) (:features :io :js-ffi :state)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.comp.qrcode
          :require
            respo-ui.core :refer $ hsl
            respo-ui.core :as ui
            respo.core :refer $ defcomp defeffect <> div button textarea span input img
            respo.comp.space :refer $ =<
            reel.comp.reel :refer $ comp-reel
            app.config :refer $ dev?
            |qrcode :as qrcode
            js-ffi.browser :as browser
            js-ffi.contract :as contract
            js-ffi.shared :as shared
    'app.config $ %{} 'FileEntry
      :defs $ {}
        'dev? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def dev?
            = |dev $ .unwrap-or (get-env |mode) |release
          :examples $ []
          :schema $ quote Bool
        'site $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def site
            {} (:dev-ui |http://localhost:8100/main-fonts.css) (:release-ui |http://cdn.tiye.me/favored-fonts/main-fonts.css) (:cdn-url |http://cdn.tiye.me/qrcode-shelf/) (:title "|QR Code") (:icon |http://cdn.tiye.me/logo/qrcode-shelf.png) (:storage-key |qrcode-shelf)
          :examples $ []
          :schema $ quote $ Map Tag String
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.config
    'app.main $ %{} 'FileEntry
      :defs $ {}
        '*mounted? $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *mounted? false
          :examples $ []
          :schema $ quote $ Ref Bool
        '*reel $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defref *reel (typed/new-reel schema/store)
          :examples $ []
          :schema $ quote $ Ref
            typed/State schema/Op $ Map Tag schema/StateValue
        'dispatch! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn dispatch! (op)
            when config/dev? $ println |Dispatch: op
            reset! *reel $ typed/record-op updater @*reel op (generate-id!) (shared/now-ms)
            when @*mounted? $ render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn schema/Op (-> Unit) (:features :io :js-ffi :state)
        'main! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn main! () (println |Running-mode: config/dev?)
            when config/dev? $ calcit.js/load-console-formatter!
            match
              browser/storage-get $ .unwrap $ get config/site :storage-key
              (:some raw)
                match
                  try-parse-cirru-edn-as raw $ Map Tag app.schema/StateValue
                  (:ok saved)
                    dispatch! $ schema/Op :hydrate-storage saved
                  (:err _)
                    raise "|Unable to parse QRcode Shelf storage; original data retained and automatic saving not started."
              (:none) &unit
            reset! *mounted? true
            render-app!
            listen-devtools! |a on-control!
            browser/set-before-unload! $ fn (e) (persist-storage!)
            browser/set-interval! persist-storage! 60000
            println |App-started.
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'mount-target $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn mount-target ()
            .unwrap $ respo-browser/query-selector |.app
          :examples $ []
          :schema $ quote $ Fn (-> respo.dom/DomElement) (:features :js-ffi)
        'on-control! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn on-control! (control)
            reset! *reel $ typed/apply-control updater @*reel control
            when @*mounted? $ render-app!
            , &unit
          :examples $ []
          :schema $ quote $ Fn typed/Control (-> Unit) (:features :io :js-ffi :state)
        'persist-storage! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn persist-storage! ()
            browser/storage-set!
              .unwrap $ get config/site :storage-key
              format-cirru-edn $ :store @*reel
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :js-ffi :state)
        'reload! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn reload! () (clear-cache!)
            reset! *reel $ typed/refresh updater @*reel schema/store
            render-app!
            println |Code-updated.
            , &unit
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'render-app! $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn render-app! ()
            render-with! (mount-target)
              fn () $ comp-container @*reel on-control!
              , dispatch!
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io :js-ffi :state)
        'snippets $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn snippets () (println config/site)
          :examples $ []
          :schema $ quote $ Fn (-> Unit) (:features :io)
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.main
          :require
            respo.core :refer $ render-with! clear-cache!
            app.comp.container :refer $ comp-container
            app.updater :refer $ updater
            app.schema :as schema
            reel.util :refer $ listen-devtools!
            reel.typed :as typed
            app.config :as config
            js-ffi.browser :as browser
            js-ffi.shared :as shared
            respo.ffi.browser :as respo-browser
    'app.schema $ %{} 'FileEntry
      :defs $ {}
        'BarcodeFormat $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum BarcodeFormat (:code-128) (:gs1-128)
          :examples $ []
          :schema $ quote EnumDef
        'BarcodeMenuItem $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defenum BarcodeMenuItem (:item Tag String)
          :examples $ []
          :schema $ quote EnumDef
        'CodeView $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defstruct CodeView (:id String) (:code String) (:time Number)
            :note $ Option String
            :barcode? Bool
            :format app.schema/BarcodeFormat
          :examples $ []
          :schema $ quote StructDef
        'Op $ %{} 'CodeEntry
          :doc "|Dispatch Op of QRCode Shelf, bound to the :dispatch-op type slot. Reel Control is delivered through its own callback."
          :code $ quote $ defenum Op
            :states (List respo.schema/CoordKey) StateValue
            :plugin-state (List respo.schema/CoordKey) (Map respo.schema/CoordKey StateValue)
            :hydrate-storage $ Map Tag StateValue
            :add-code String
            :touch-code String
            :pointer String
            :remove-code String
            :note-code String $ Option String
            :code-format String app.schema/BarcodeFormat
            :toggle-barcode String
          :examples $ []
          :schema $ quote EnumDef
        'StateValue $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defunion StateValue Bool Number String Tag (Option StateValue) (List StateValue) (Map respo.schema/CoordKey StateValue)
          :examples $ []
          :schema $ quote UnionDef
        'decode-barcode-format $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn decode-barcode-format (raw)
            match (try-decode-map-as raw Tag)
              (:ok t)
                if (= t :gs1-128) (app.schema/BarcodeFormat :gs1-128) (app.schema/BarcodeFormat :code-128)
              (:err _) (app.schema/BarcodeFormat :code-128)
          :examples $ []
          :schema $ quote $ Fn Input (-> BarcodeFormat) (:generics Input)
        'legacy-not $ %{} 'CodeEntry
          :doc "|Preserve JavaScript truthiness when toggling old barcode values."
          :code $ quote $ defn legacy-not (value)
            not $ decode-map-as (js/Boolean value) Bool
          :examples $ []
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:features :js-ffi)
        'legacy-truthy? $ %{} 'CodeEntry
          :doc "|Preserve legacy truthiness for values read from old stores."
          :code $ quote $ defn legacy-truthy? (value)
            if (nil? value) false $ match
              try-decode-map-as value $ Option StateValue
              (:ok opt)
                match opt
                  (:none) false
                  (:some inner)
                    match (try-decode-map-as inner Bool)
                      (:ok b) b
                      (:err _)
                        match (try-decode-map-as inner Unit)
                          (:ok _) false
                          (:err _) true
              (:err _)
                match (try-decode-map-as value Bool)
                  (:ok b) b
                  (:err _)
                    match (try-decode-map-as value Unit)
                      (:ok _) false
                      (:err _) true
          :examples $ []
          :schema $ quote $ Fn T (-> Bool) (:generics T) (:open :decode)
          :tests $ [] $ %{} 'TestEntry (:name |legacy-conditions)
            :code $ quote $ do
              assert= false $ legacy-truthy? None
              assert= false $ legacy-truthy? &unit
              assert= false $ legacy-truthy? false
              assert= true $ legacy-truthy? true
              assert= true $ legacy-truthy? 0
              assert= true $ legacy-truthy? |
            :tags $ #{} :unit
        'parse-store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn parse-store (raw)
            try-parse-cirru-edn-as raw $ Map Tag app.schema/StateValue
          :examples $ []
          :schema $ quote $ Fn String
            -> $ Result (Map Tag StateValue) String
            :open :decode
        'plugin-state-op $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn plugin-state-op (cursor state)
            Op :plugin-state cursor $ decode-map-as state $ Map respo.schema/CoordKey StateValue
          :examples $ []
          :schema $ quote $ Fn (List respo.schema/CoordKey) (Map K V) (-> Op) (:generics K V)
        'read-code-view $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-code-view (fields)
            let
                note $ match (get fields :note)
                  (:some value)
                    match value
                      (String text) (Some text)
                      _ None
                  (:none) None
                barcode-flag $ match (get fields :barcode?)
                  (:some v)
                    match v
                      (Bool b) b
                      _ $ legacy-truthy? v
                  (:none) false
                format-val $ match (get fields :barcode-format)
                  (:some v)
                    match v
                      (Tag t) (decode-barcode-format t)
                      (String s) (decode-barcode-format s)
                      _ $ BarcodeFormat :code-128
                  (:none) (BarcodeFormat :code-128)
              CodeView :id
                decode-map-as
                  .unwrap $ get fields :id
                  , String
                , :code
                  decode-map-as
                    .unwrap $ get fields :code
                    , String
                  , :time
                    decode-map-as
                      .unwrap $ get fields :time
                      , Number
                    , :note note :barcode? barcode-flag :format format-val
          :examples $ []
          :schema $ quote $ Fn (Map Tag StateValue) (-> CodeView)
        'read-codes $ %{} 'CodeEntry (:doc |)
          :code $ quote $ defn read-codes (store)
            let
                raw-codes $ decode-map-as
                  .unwrap $ get store :codes
                  Map respo.schema/CoordKey $ Map Tag StateValue
                empty-codes $ assert-type ({})
                  Map String $ Map Tag StateValue
              foldl (.to-list raw-codes) empty-codes $ fn (acc pair)
                let
                    k $ nth pair 0
                    v $ nth pair 1
                    key-str $ match k
                      (String s) s
                      (Tag t) (.to-string t)
                      (Number n) (str n)
                  assoc acc key-str v
          :examples $ []
          :schema $ quote $ Fn (Map Tag StateValue)
            -> $ Map String $ Map Tag StateValue
        'store $ %{} 'CodeEntry (:doc |)
          :code $ quote $ def store
            {}
              :states $ {} $ :cursor
                assert-type ([]) (List StateValue)
              :codes $ assert-type ({}) (Map respo.schema/CoordKey StateValue)
              :pointer None
          :examples $ []
          :schema $ quote $ Map Tag StateValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.schema
    'app.updater $ %{} 'FileEntry
      :defs $ {} $ 'updater
        %{} 'CodeEntry (:doc |)
          :code $ quote $ defn updater (store op op-id op-time)
            match op
              (:states cursor state)
                assoc store :states $ decode-map-as
                  respo.cursor/update-state-tree
                    .unwrap-or (get store :states) ({})
                    , cursor state
                  , schema/StateValue
              (:plugin-state cursor state)
                assoc store :states $ decode-map-as
                  respo.cursor/update-state-tree
                    .unwrap-or (get store :states) ({})
                    , cursor state
                  , schema/StateValue
              (:hydrate-storage value) value
              (:add-code value)
                let
                    codes $ schema/read-codes store
                    entry $ assert-type
                      {} (:id op-id) (:code value) (:time op-time) (:note None) (:timestamp None) (:barcode? false) (:barcode-format None)
                      Map Tag schema/StateValue
                  -> store
                    assoc :codes $ decode-map-as (assoc codes op-id entry) schema/StateValue
                    assoc :pointer op-id
              (:touch-code id)
                let
                    codes $ schema/read-codes store
                    entry $ match (get codes id)
                      (:some existing) (assoc existing :time op-time)
                      (:none)
                        assert-type
                          {} $ :time op-time
                          Map Tag schema/StateValue
                  assoc store :codes $ decode-map-as (assoc codes id entry) schema/StateValue
              (:pointer id) (assoc store :pointer id)
              (:remove-code id)
                let
                    codes $ schema/read-codes store
                  -> store
                    assoc :codes $ decode-map-as (dissoc codes id) schema/StateValue
                    assoc :pointer None
              (:note-code id note)
                let
                    codes $ schema/read-codes store
                    note-val $ match note
                      (:some text) (assert-type text schema/StateValue)
                      (:none) (assert-type None schema/StateValue)
                    entry $ match (get codes id)
                      (:some existing) (assoc existing :note note-val)
                      (:none)
                        assert-type
                          {} $ :note note-val
                          Map Tag schema/StateValue
                  assoc store :codes $ decode-map-as (assoc codes id entry) schema/StateValue
              (:code-format id format)
                let
                    codes $ schema/read-codes store
                    fmt-tag $ match format
                      (:code-128) :code-128
                      (:gs1-128) :gs1-128
                    entry $ match (get codes id)
                      (:some existing) (assoc existing :barcode-format fmt-tag)
                      (:none)
                        assert-type
                          {} $ :barcode-format fmt-tag
                          Map Tag schema/StateValue
                  assoc store :codes $ decode-map-as (assoc codes id entry) schema/StateValue
              (:toggle-barcode id)
                let
                    codes $ schema/read-codes store
                    current-flag $ match (get codes id)
                      (:some existing)
                        match (get existing :barcode?)
                          (:some v) (schema/legacy-not v)
                          (:none) true
                      (:none) true
                    entry $ match (get codes id)
                      (:some existing) (assoc existing :barcode? current-flag)
                      (:none)
                        assert-type
                          {} $ :barcode? current-flag
                          Map Tag schema/StateValue
                  assoc store :codes $ decode-map-as (assoc codes id entry) schema/StateValue
          :examples $ []
          :schema $ quote $ Fn (Map Tag schema/StateValue) schema/Op String Number
            -> $ Map Tag schema/StateValue
      :ns $ %{} 'NsEntry (:doc |)
        :code $ quote $ ns app.updater
          :require
            respo.cursor :refer $ update-states
            app.schema :as schema
