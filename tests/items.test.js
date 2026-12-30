const test=require("node:test"),assert=require("node:assert/strict");
const {validDate,initialItems,summarize,filterItems,registerItem,toggleReturn}=require("../site/items.js");
const sample={description:"Blue water bottle",location:"Library",category:"Accessories",foundDate:"2026-12-28"};
test("six seed items and independent copies",()=>{let x=initialItems();assert.deepEqual(summarize(x),{total:6,unclaimed:4,returned:2});x[0].status="Returned";assert.equal(initialItems()[0].status,"Unclaimed");});
test("category, location and case-insensitive ID filters",()=>{assert.deepEqual(filterItems(initialItems(),"Stationery"," library ").map(x=>x.id),["F101"]);assert.equal(filterItems(initialItems(),"","f103").length,1);});
test("register creates new unclaimed item without mutating old records",()=>{let x=initialItems(),next=registerItem(x,sample);assert.equal(next.at(-1).id,"F107");assert.deepEqual(summarize(next),{total:7,unclaimed:5,returned:2});assert.equal(x.length,6);});
test("reject blank, unknown category and invalid calendar date",()=>{assert.throws(()=>registerItem(initialItems(),{...sample,description:" "}));assert.throws(()=>registerItem(initialItems(),{...sample,category:"Unknown"}));assert.throws(()=>registerItem(initialItems(),{...sample,foundDate:"2026-02-30"}));});
test("valid dates check real calendar dates",()=>{assert.equal(validDate("2024-02-29"),true);assert.equal(validDate("2026-02-29"),false);assert.equal(validDate("12/28/2026"),false);});
test("mark returned and undo restores summary",()=>{let x=toggleReturn(initialItems(),"F101");assert.deepEqual(summarize(x),{total:6,unclaimed:3,returned:3});assert.deepEqual(summarize(toggleReturn(x,"F101")),{total:6,unclaimed:4,returned:2});});

const {ageInDays,isReviewDue,countReviewDue}=require("../site/items.js");
test("exact seven-day boundary and six-day exclusion",()=>{const x=initialItems();assert.equal(ageInDays("2026-12-20","2026-12-27"),7);assert.equal(isReviewDue(x[1],"2026-12-27"),true);assert.equal(isReviewDue(x[1],"2026-12-26"),false);assert.equal(countReviewDue(x,"2026-12-26"),1);});
test("future and returned items are excluded",()=>{const x=initialItems();assert.equal(isReviewDue(x[1],"2026-12-19"),false);assert.equal(isReviewDue(x[4],"2026-12-28"),false);assert.equal(countReviewDue(x,"2026-12-28"),2);});
test("review filter combines with category and search",()=>{assert.deepEqual(filterItems(initialItems(),"Stationery","library",{dueOnly:true,asOf:"2026-12-28"}).map(i=>i.id),["F101"]);});
test("review count updates after register, return and undo",()=>{const x=registerItem(initialItems(),{...sample,foundDate:"2026-12-21"});assert.equal(countReviewDue(x,"2026-12-28"),3);const r=toggleReturn(x,"F107");assert.equal(countReviewDue(r,"2026-12-28"),2);assert.equal(countReviewDue(toggleReturn(r,"F107"),"2026-12-28"),3);});
test("intentional fail",()=>assert.fail("demo"));
