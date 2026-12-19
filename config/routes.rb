Rails.application.routes.draw do
  # BEGIN GLOBAL SYNERGY LEGACY REDIRECTS
  get "/grades/crs-crs1-crs2", to: redirect("/posts/crs-1-vs-crs-2-differences-applications-selection", status: 301)
  get "/grades/treated-distillate-aromatic-extract-tdae", to: redirect("/posts/tdae-dae-mes-trae-rubber-process-oils-guide", status: 301)
  get "/grades/distillate-aromatic-extracts-dae", to: redirect("/posts/tdae-dae-mes-trae-rubber-process-oils-guide", status: 301)
  get "/grades/mild-extracted-solvate-mes", to: redirect("/posts/tdae-dae-mes-trae-rubber-process-oils-guide", status: 301)
  get "/grades/treated-residual-aromatic-extract-trae", to: redirect("/posts/tdae-dae-mes-trae-rubber-process-oils-guide", status: 301)
  get "/grades/mc-30", to: redirect("/products/cutback-bitumen/cutback-bitumen-medium-curing", status: 301)
  get "/grades/mc-70", to: redirect("/products/cutback-bitumen/cutback-bitumen-medium-curing", status: 301)
  get "/grades/mc-250", to: redirect("/products/cutback-bitumen/cutback-bitumen-medium-curing", status: 301)
  get "/grades/mc-3000", to: redirect("/products/cutback-bitumen/cutback-bitumen-medium-curing", status: 301)
  get "/grades/rc-250", to: redirect("/products/cutback-bitumen/cutback-bitumen-rapid-curing", status: 301)
  get "/grades/20-30", to: redirect("/posts/penetration-bitumen-20-30-70-100-160-220-guide", status: 301)
  get "/grades/70-100", to: redirect("/posts/penetration-bitumen-20-30-70-100-160-220-guide", status: 301)
  get "/grades/160-220", to: redirect("/posts/penetration-bitumen-20-30-70-100-160-220-guide", status: 301)
  get "/posts/waterproofing-with-bitumen-an-essential-application", to: redirect("/posts/bitumen-waterproofing-membranes-coatings", status: 301)
  get "/posts/waterproofing-with-bitumen-an-essential-application-part-2", to: redirect("/posts/bitumen-waterproofing-membranes-coatings", status: 301)
  get "/posts/roofing-with-bitumen-harnessing-the-power-of-a-reliable-protector", to: redirect("/posts/bitumen-roofing-systems-installation-maintenance", status: 301)
  get "/posts/roofing-with-bitumen-harnessing-the-power-of-a-reliable-protector-part-2", to: redirect("/posts/bitumen-roofing-systems-installation-maintenance", status: 301)
  get "/posts/roofing-with-bitumen-harnessing-the-power-of-a-reliable-protector-part-3", to: redirect("/posts/bitumen-roofing-systems-installation-maintenance", status: 301)
  get "/posts/base-oil-grades-applications-and-advantages", to: redirect("/posts/base-oil-groups-i-ii-iii-guide", status: 301)
  get "/posts/base-oil-grades-applications-and-advantages-2", to: redirect("/posts/base-oil-groups-i-ii-iii-guide", status: 301)
  get "/grades/85-40", to: redirect("/products/oxidized-bitumen/85-40", status: 301)
  get "/grades/90-10", to: redirect("/products/oxidized-bitumen/90-10", status: 301)
  get "/grades/90-15", to: redirect("/products/oxidized-bitumen/90-15", status: 301)
  get "/grades/1-to-3-oil-content", to: redirect("/products/semi-refined-paraffin-wax/1-to-3-oil-content", status: 301)
  get "/grades/n234", to: redirect("/products/carbon-black/carbon-black-n234", status: 301)
  get "/grades/n326", to: redirect("/products/carbon-black/carbon-black-n326", status: 301)
  get "/grades/n330", to: redirect("/products/carbon-black/carbon-black-n330", status: 301)
  get "/grades/sn-150", to: redirect("/products/base-oil/base-oil-sn-150", status: 301)
  get "/grades/sn-500", to: redirect("/products/base-oil/base-oil-sn-500", status: 301)
  get "/grades/80-100", to: redirect("/products/penetration-bitumen/bitumen-penetration-80-100", status: 301)
  get "/grades/40-50", to: redirect("/products/penetration-bitumen/bitumen-penetration-40-50", status: 301)
  get "/grades/85-25", to: redirect("/products/oxidized-bitumen/oxidized-bitumen-85-25", status: 301)
  get "/grades/foots-oil", to: redirect("/products/footsoil", status: 301)
  get "/products/foots-oil", to: redirect("/products/footsoil", status: 301)
  get "/posts/understanding-rpo-grades-choosing-the-right-rubber-process-oil", to: redirect("/posts/rubber-process-oil-rpo-types-applications", status: 301)
  get "/posts/quick-brief-to-rpo-types", to: redirect("/posts/rubber-process-oil-rpo-types-applications", status: 301)
  get "/posts/saudi-arabia-is-cooking-up-a-surprise-for-the-oil-markets", to: redirect("/posts/saudi-production-cuts-oil-markets-2023-archive", status: 301)
  get "/posts/applications", to: redirect("/posts?type=applications", status: 301)
  get "/posts/news", to: redirect("/posts", status: 301)
  get "/posts/articles", to: redirect("/posts", status: 301)
  get "/inquries/new", to: redirect("/inquiry", status: 301)
  get "/posts/slack-wax-market-set-to-experience-moderate-growth-projected-to-reach-3-88-billion-in-2023-with-a-cagr-of-1-5", to: redirect("/posts/slack-wax-market-outlook-2023-archive", status: 301)
  get "/posts/global-base-oils-week-of-aug-7-price-outlook-arbitrage", to: redirect("/posts/global-base-oil-price-outlook-august-2023-archive", status: 301)
  # END GLOBAL SYNERGY LEGACY REDIRECTS
  # BEGIN GSC VERIFIED GRADE REDIRECTS
  get "/grades/115-15", to: redirect("/products/oxidized-bitumen/oxidized-bitumen-115-15", status: 301)
  get "/grades/60-70", to: redirect("/products/penetration-bitumen/bitumen-penetration-60-70", status: 301)
  get "/grades/95-25", to: redirect("/products/oxidized-bitumen/oxidized-bitumen-95-25", status: 301)
  get "/grades/n220", to: redirect("/products/carbon-black/carbon-black-n220", status: 301)
  get "/grades/n339", to: redirect("/products/carbon-black/carbon-black-n339", status: 301)
  get "/grades/n375", to: redirect("/products/carbon-black/carbon-black-n375", status: 301)
  get "/grades/n550", to: redirect("/products/carbon-black/carbon-black-n550", status: 301)
  get "/grades/n660", to: redirect("/products/carbon-black/carbon-black-n660", status: 301)
  # END GSC VERIFIED GRADE REDIRECTS


get "/up" => proc { [ 200, { "Content-Type" => "text/plain" }, [ "OK" ] ] }
  get "search/index"
  devise_for :users,
           skip: [ :registrations ],
           controllers: {
             sessions: "users/sessions"
           }
  root "home#index"

  post "/newsletter", to: "pages#create_newsletter", as: :newsletter

  get "/inquiry", to: "inquiry#inquiry", as: :inquiry
  post "/inquiry", to: "inquiry#create"



  # Pages
  get "/contact", to: "pages#contact", as: :contact
  post "/contact", to: "pages#create_contact"


  get "/about", to: "pages#about", as: :about
  get "/supply-chain", to: "pages#supply_chain", as: :supply_chain

  get "/privacy-policy", to: "pages#privacy_policy", as: :privacy_policy

  # Products routes with custom collection routes
  resources :products do
  collection do
    get :bitumen
  end
  end




  resources :specifications
  resources :packings
  # Product-scoped public URLs. Keep legacy resource routes as fallbacks.
  # Specific packing route must come before the generic grade route.
  get "/products/:product_id/packings/:id", to: "product_packings#show", as: :product_packing
  get "/products/:product_id/:id", to: "grades#show", as: :product_grade

  resources :grades
  resources :posts
  resources :tags
  resources :post_tags
  resources :inquiry, only: [ :new, :create ]

  get "/search", to: "search#index", as: :search

  get "sitemap.xml", to: "sitemaps#show", defaults: { format: "xml" }
end
